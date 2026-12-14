import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/share/image_share_channel.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/core/share/share_result.dart';
import 'package:yakku/core/share/story_image_service.dart';
import 'package:yakku/core/share/web_share_fallback.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);
typedef PosterImageRenderer = Future<File> Function();
typedef ImageSharer =
    Future<ImageShareOutcome> Function({
      required String imagePath,
      required ImageShareTarget target,
    });

/// Shares a PNG with [text] as its caption.
typedef CaptionedImageSharer =
    Future<ImageShareOutcome> Function({
      required String imagePath,
      required ImageShareTarget target,
      required String text,
    });
typedef LinkCopier = Future<void> Function(String text);

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

Future<ImageShareOutcome> _shareImageNatively({
  required String imagePath,
  required ImageShareTarget target,
}) =>
    const ImageShareChannel().shareImage(imagePath: imagePath, target: target);

Future<ImageShareOutcome> _shareCaptionedImageNatively({
  required String imagePath,
  required ImageShareTarget target,
  required String text,
}) => const ImageShareChannel().shareImage(
  imagePath: imagePath,
  target: target,
  text: text,
);

Future<void> _writeClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

/// Opens WhatsApp with one of:
/// - the card image, captioned with the vote link, which is also copied so it
///   can be pasted (live cards, [renderCard]). WhatsApp has no way to open
///   Status directly; the user picks "My status" on its send screen.
/// - the result poster PNG alone (finished results, [renderPoster]).
/// - a prefilled vote link, when there is no image to render.
class WhatsAppShareAdapter extends SharePlatformAdapter {
  const WhatsAppShareAdapter({
    ExternalUrlLauncher launcher = _launchExternally,
    this.renderPoster,
    this.renderCard,
    ImageSharer imageSharer = _shareImageNatively,
    CaptionedImageSharer captionedImageSharer = _shareCaptionedImageNatively,
    LinkCopier copyLink = _writeClipboard,
  }) : _launcher = launcher,
       _imageSharer = imageSharer,
       _captionedImageSharer = captionedImageSharer,
       _copyLink = copyLink;

  final ExternalUrlLauncher _launcher;
  final ImageSharer _imageSharer;
  final CaptionedImageSharer _captionedImageSharer;
  final LinkCopier _copyLink;

  /// When set, shares the rendered poster image instead of the vote URL.
  final PosterImageRenderer? renderPoster;

  /// When set (and [renderPoster] is not), shares this card image together
  /// with the vote link.
  final PosterImageRenderer? renderCard;

  static const _failure = ShareFailure(
    ShareFailureReason.launchFailed,
    userMessage: "Couldn't open WhatsApp. Try Copy link instead.",
  );

  @override
  SharePlatformId get id => SharePlatformId.whatsapp;
  @override
  String get displayName => 'WhatsApp';
  @override
  IconData get icon => Icons.chat_rounded;
  @override
  Color get brandColor => YakkuPalette.whatsappGreen;

  static String formatMessage(SharePayload payload) =>
      '${payload.question}\n\nAnswer here: ${payload.url}';

  static Uri buildUri(SharePayload payload) => _webUri(formatMessage(payload));

  static Uri _webUri(String text) =>
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');

  @override
  Future<ShareResult> share(SharePayload payload) async {
    final render = renderPoster;
    if (render != null) {
      return _sharePoster(payload, render);
    }
    final card = renderCard;
    if (card != null) {
      return _shareCardWithLink(payload, card);
    }
    try {
      final opened = await _launcher(buildUri(payload));
      return opened ? const ShareSuccess() : _failure;
    } catch (e) {
      debugPrint('WhatsApp share failed: $e');
      return _failure;
    }
  }

  Future<ShareResult> _shareCardWithLink(
    SharePayload payload,
    PosterImageRenderer render,
  ) async {
    var copied = false;
    try {
      await _copyLink(payload.url.toString());
      copied = true;
    } catch (e) {
      // The link is still in the caption.
      debugPrint('WhatsApp share: clipboard failed: $e');
    }
    return _sharePoster(
      payload,
      render,
      caption: formatMessage(payload),
      successMessage: copied
          ? 'Link copied. Choose My status, and paste it if needed.'
          : null,
    );
  }

  Future<ShareResult> _sharePoster(
    SharePayload payload,
    PosterImageRenderer render, {
    String? caption,
    String? successMessage,
  }) async {
    try {
      final image = await render();
      final outcome = caption == null
          ? await _imageSharer(
              imagePath: image.path,
              target: ImageShareTarget.whatsapp,
            )
          : await _captionedImageSharer(
              imagePath: image.path,
              target: ImageShareTarget.whatsapp,
              text: caption,
            );
      return switch (outcome) {
        ImageShareOutcome.opened => ShareSuccess(
          feedbackMessage: successMessage,
        ),
        ImageShareOutcome.notInstalled => await openShareWebsite(
          launcher: _launcher,
          // A finished result has no "Answer here" wording.
          url: _webUri(caption ?? '${payload.question}\n\n${payload.url}'),
          appName: displayName,
        ),
      };
    } on StoryImageException catch (e, st) {
      debugPrint('WhatsApp share: poster failed: $e\n$st');
      return const ShareFailure(
        ShareFailureReason.unknown,
        userMessage: "Couldn't create the share image.",
      );
    } on PlatformException catch (e, st) {
      debugPrint('WhatsApp share: native failed ${e.code}\n$st');
      return ShareFailure(
        ShareFailureReason.launchFailed,
        userMessage: "Couldn't open WhatsApp (${e.code}).",
      );
    } catch (e, st) {
      debugPrint('WhatsApp share: unexpected: $e\n$st');
      return _failure;
    }
  }
}
