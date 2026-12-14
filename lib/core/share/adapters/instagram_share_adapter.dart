import 'dart:io';

import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/share/adapters/whatsapp_share_adapter.dart'
    show PosterImageRenderer;
import 'package:yakku/core/share/image_share_channel.dart';
import 'package:yakku/core/share/instagram_story_channel.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/core/share/share_result.dart';
import 'package:yakku/core/share/story_image_service.dart';
import 'package:yakku/core/share/web_share_fallback.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);
typedef ClipboardWriter = Future<void> Function(String text);

/// Renders the story card for [question] and [options] to a temp PNG.
typedef StoryImageRenderer =
    Future<File> Function(String question, List<String> options);

/// Hands the PNG to Instagram's Story composer.
typedef InstagramStorySharer =
    Future<InstagramStoryOutcome> Function({
      required String imagePath,
      required String linkText,
    });

/// Opens Instagram's send / Direct inbox with [text] ready to paste.
/// True when Instagram opened.
typedef InstagramDirectOpener = Future<bool> Function(String text);

typedef ImageSharer =
    Future<ImageShareOutcome> Function({
      required String imagePath,
      required ImageShareTarget target,
    });

const MethodChannel _instagramChannel = MethodChannel(
  'com.yakku.app/instagram_story',
);

Future<bool> _openDirectNatively(String text) async {
  try {
    final value = await _instagramChannel.invokeMethod<String>('openDirect', {
      'text': text,
    });
    return value == 'opened';
  } catch (e) {
    debugPrint('Instagram direct: $e');
    return false;
  }
}

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

Future<void> _writeClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

final StoryImageService _storyImages = StoryImageService();

Future<File> _defaultRenderStoryImage(String question, List<String> options) =>
    _storyImages.render(question: question, options: options);

Future<InstagramStoryOutcome> _shareStoryNatively({
  required String imagePath,
  required String linkText,
}) => const InstagramStoryChannel().shareToStory(
  imagePath: imagePath,
  linkText: linkText,
);

Future<ImageShareOutcome> _shareImageNatively({
  required String imagePath,
  required ImageShareTarget target,
}) =>
    const ImageShareChannel().shareImage(imagePath: imagePath, target: target);

/// Where inside Instagram the user lands.
enum InstagramDestination {
  /// The send-a-message screen (Direct inbox), to pick a friend and paste the link.
  inbox,

  /// Story composer, preloaded with the Yakku card image.
  story,
}

/// Opens Instagram at [destination] after copying the public poll link to the
/// clipboard (Instagram offers no way to prefill text), so the user can paste
/// it. Nothing is posted or sent here.
///
/// For [InstagramDestination.story] the Yakku card is rendered to a 1080x1920
/// PNG and passed to Instagram's Story composer. The copied link is *not*
/// turned into a Link sticker automatically; the user adds one and pastes it.
///
/// When [renderPoster] is set on inbox, the finished-result poster PNG is
/// shared into Instagram instead of a text/URL Direct open.
class InstagramShareAdapter extends SharePlatformAdapter {
  const InstagramShareAdapter(
    this.destination, {
    ExternalUrlLauncher launcher = _launchExternally,
    ClipboardWriter clipboard = _writeClipboard,
    StoryImageRenderer renderStoryImage = _defaultRenderStoryImage,
    InstagramStorySharer storySharer = _shareStoryNatively,
    InstagramDirectOpener openDirect = _openDirectNatively,
    ImageSharer imageSharer = _shareImageNatively,
    this.copyLink = true,
    this.renderPoster,
  }) : _launcher = launcher,
       _clipboard = clipboard,
       _renderStoryImage = renderStoryImage,
       _storySharer = storySharer,
       _openDirect = openDirect,
       _imageSharer = imageSharer;

  final InstagramDestination destination;

  /// When false, the public URL is not written to the clipboard or the story
  /// pasteboard. Used when the shared thing is the card image itself.
  final bool copyLink;

  /// When set on [InstagramDestination.inbox], shares this poster PNG instead
  /// of opening Direct with a link.
  final PosterImageRenderer? renderPoster;
  final ExternalUrlLauncher _launcher;
  final ClipboardWriter _clipboard;
  final StoryImageRenderer _renderStoryImage;
  final InstagramStorySharer _storySharer;
  final InstagramDirectOpener _openDirect;
  final ImageSharer _imageSharer;

  @override
  SharePlatformId get id => destination == InstagramDestination.inbox
      ? SharePlatformId.instagramDm
      : SharePlatformId.instagramStory;
  @override
  String get displayName => destination == InstagramDestination.inbox
      ? 'Instagram'
      : 'Instagram Story';
  @override
  IconData get icon => Icons.photo_camera_outlined;
  @override
  Color get brandColor => YakkuPalette.instagramPink;

  static const String _openFailedMessage =
      "Couldn't open Instagram. Try Copy link instead.";

  /// Web URL, which universal-links into the app when installed and otherwise
  /// opens in the browser.
  List<Uri> get _targets => switch (destination) {
    InstagramDestination.inbox => [
      Uri.parse('https://www.instagram.com/direct/inbox/'),
    ],
    InstagramDestination.story => [Uri.parse('https://www.instagram.com/')],
  };

  @override
  Future<ShareResult> share(SharePayload payload) async {
    if (destination == InstagramDestination.story) {
      if (copyLink) await _copyLink(payload);
      return _shareStory(payload);
    }
    final render = renderPoster;
    if (render != null) {
      return _sharePoster(payload, render);
    }
    if (copyLink) await _copyLink(payload);
    if (await _openDirect(payload.url.toString())) {
      return ShareSuccess(
        feedbackMessage: copyLink
            ? 'Link copied. Paste it in Instagram.'
            : 'Opened in Instagram.',
      );
    }
    return _openInstagram();
  }

  Future<ShareResult> _sharePoster(
    SharePayload payload,
    PosterImageRenderer render,
  ) async {
    try {
      final image = await render();
      final outcome = await _imageSharer(
        imagePath: image.path,
        target: ImageShareTarget.instagram,
      );
      return switch (outcome) {
        ImageShareOutcome.opened => const ShareSuccess(
          feedbackMessage: 'Opened in Instagram.',
        ),
        ImageShareOutcome.notInstalled => await _openWebsite(payload),
      };
    } on StoryImageException catch (e, st) {
      debugPrint('Instagram share: poster failed: $e\n$st');
      return const ShareFailure(
        ShareFailureReason.unknown,
        userMessage: "Couldn't create the share image.",
      );
    } on PlatformException catch (e, st) {
      debugPrint('Instagram share: poster native failed ${e.code}\n$st');
      return ShareFailure(
        ShareFailureReason.launchFailed,
        userMessage: "Couldn't open Instagram (${e.code}).",
      );
    } catch (e, st) {
      debugPrint('Instagram share: poster unexpected: $e\n$st');
      return const ShareFailure(
        ShareFailureReason.unknown,
        userMessage: "Couldn't open Instagram.",
      );
    }
  }

  Future<bool> _copyLink(SharePayload payload) async {
    try {
      await _clipboard(payload.url.toString());
      return true;
    } catch (e) {
      debugPrint('Instagram share: clipboard failed: $e');
      return false;
    }
  }

  Future<ShareResult> _openWebsite(SharePayload payload) async =>
      openShareWebsite(
        launcher: _launcher,
        url: _targets.first,
        appName: 'Instagram',
        linkCopied: await _copyLink(payload),
      );

  Future<ShareResult> _openInstagram() async {
    for (final uri in _targets) {
      try {
        if (await _launcher(uri)) {
          return ShareSuccess(
            feedbackMessage: copyLink
                ? 'Link copied. Paste it in Instagram.'
                : 'Opened in Instagram.',
          );
        }
      } catch (e) {
        debugPrint('Instagram share: launch $uri failed: $e');
      }
    }
    return const ShareFailure(
      ShareFailureReason.launchFailed,
      userMessage: _openFailedMessage,
    );
  }

  Future<ShareResult> _shareStory(SharePayload payload) async {
    if (!InstagramStoryConfig.isConfigured) {
      debugPrint(
        'Instagram share: META_APP_ID is not set. Pass '
        '--dart-define=META_APP_ID=<id>; Instagram may reject the Story.',
      );
    }
    try {
      final image = await _renderStoryImage(payload.question, payload.options);
      debugPrint(
        'Instagram share: story image ready path=${image.path} '
        'bytes=${image.lengthSync()}',
      );
      // Deliberately not deleted here: Instagram reads the file asynchronously
      // after the intent launches. The next render clears stale files.
      final outcome = await _storySharer(
        imagePath: image.path,
        linkText: copyLink ? payload.url.toString() : '',
      );
      debugPrint('Instagram share: native outcome=$outcome');
      return switch (outcome) {
        InstagramStoryOutcome.opened => ShareSuccess(
          feedbackMessage: copyLink
              ? 'Link copied. Add a Link sticker to your story.'
              : 'Opened in Instagram.',
        ),
        InstagramStoryOutcome.notInstalled => await _openWebsite(payload),
      };
    } on StoryImageException catch (e, st) {
      debugPrint('Instagram share: story image failed: $e\n$st');
      return ShareFailure(
        ShareFailureReason.unknown,
        userMessage: copyLink
            ? "Couldn't create the story image. The link is copied."
            : "Couldn't create the story image.",
      );
    } on PlatformException catch (e, st) {
      debugPrint(
        'Instagram share: native failed code=${e.code} '
        'message=${e.message}\n$st',
      );
      return ShareFailure(
        ShareFailureReason.launchFailed,
        userMessage: copyLink
            ? "Couldn't open the Instagram Story (${e.code}). "
                  'The link is copied.'
            : "Couldn't open the Instagram Story (${e.code}).",
      );
    } catch (e, st) {
      debugPrint('Instagram share: unexpected failure: $e\n$st');
      return ShareFailure(
        ShareFailureReason.unknown,
        userMessage: copyLink
            ? "Couldn't open the Instagram Story. The link is copied."
            : "Couldn't open the Instagram Story.",
      );
    }
  }
}
