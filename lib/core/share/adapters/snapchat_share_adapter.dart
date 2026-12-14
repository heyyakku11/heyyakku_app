import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/share/adapters/whatsapp_share_adapter.dart'
    show PosterImageRenderer;
import 'package:yakku/core/share/image_share_channel.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/core/share/share_result.dart';
import 'package:yakku/core/share/story_image_service.dart';
import 'package:yakku/core/share/web_share_fallback.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);
typedef ClipboardWriter = Future<void> Function(String text);
typedef ImageSharer =
    Future<ImageShareOutcome> Function({
      required String imagePath,
      required ImageShareTarget target,
    });

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

Future<void> _writeClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

Future<ImageShareOutcome> _shareImageNatively({
  required String imagePath,
  required ImageShareTarget target,
}) =>
    const ImageShareChannel().shareImage(imagePath: imagePath, target: target);

/// Opens Snapchat with a link sticker (live cards) or the result poster PNG.
class SnapchatShareAdapter extends SharePlatformAdapter {
  const SnapchatShareAdapter({
    ExternalUrlLauncher launcher = _launchExternally,
    ClipboardWriter clipboard = _writeClipboard,
    this.copyLink = true,
    this.renderPoster,
    ImageSharer imageSharer = _shareImageNatively,
  }) : _launcher = launcher,
       _clipboard = clipboard,
       _imageSharer = imageSharer;

  final ExternalUrlLauncher _launcher;
  final ClipboardWriter _clipboard;
  final ImageSharer _imageSharer;

  /// When false, the public URL is not written to the clipboard.
  final bool copyLink;

  /// When set, shares the rendered poster image instead of the vote URL.
  final PosterImageRenderer? renderPoster;

  static const _failure = ShareFailure(
    ShareFailureReason.launchFailed,
    userMessage: "Couldn't open Snapchat. Try Copy link instead.",
  );

  @override
  SharePlatformId get id => SharePlatformId.snapchat;
  @override
  String get displayName => 'Snapchat';
  @override
  IconData get icon => Icons.chat_bubble_outline_rounded;
  @override
  Color get brandColor => YakkuPalette.snapchatYellow;
  @override
  Color get onBrandColor => YakkuPalette.black;

  static Uri buildUri(SharePayload payload) => Uri.parse(
    'https://www.snapchat.com/scan'
    '?attachmentUrl=${Uri.encodeComponent(payload.url.toString())}',
  );

  @override
  Future<ShareResult> share(SharePayload payload) async {
    final render = renderPoster;
    if (render != null) {
      return _sharePoster(payload, render);
    }
    if (copyLink) {
      try {
        await _clipboard(payload.url.toString());
      } catch (e) {
        debugPrint('Snapchat share: clipboard failed: $e');
      }
    }
    try {
      final opened = await _launcher(buildUri(payload));
      return opened
          ? ShareSuccess(
              feedbackMessage: copyLink
                  ? 'Link copied. Paste it in Snapchat if needed.'
                  : null,
            )
          : _failure;
    } catch (e) {
      debugPrint('Snapchat share failed: $e');
      return _failure;
    }
  }

  Future<ShareResult> _openWebsite(SharePayload payload) async {
    var copied = false;
    try {
      await _clipboard(payload.url.toString());
      copied = true;
    } catch (e) {
      debugPrint('Snapchat share: clipboard failed: $e');
    }
    return openShareWebsite(
      launcher: _launcher,
      url: buildUri(payload),
      appName: displayName,
      linkCopied: copied,
    );
  }

  Future<ShareResult> _sharePoster(
    SharePayload payload,
    PosterImageRenderer render,
  ) async {
    try {
      final image = await render();
      final outcome = await _imageSharer(
        imagePath: image.path,
        target: ImageShareTarget.snapchat,
      );
      return switch (outcome) {
        ImageShareOutcome.opened => const ShareSuccess(),
        ImageShareOutcome.notInstalled => await _openWebsite(payload),
      };
    } on StoryImageException catch (e, st) {
      debugPrint('Snapchat share: poster failed: $e\n$st');
      return const ShareFailure(
        ShareFailureReason.unknown,
        userMessage: "Couldn't create the share image.",
      );
    } on PlatformException catch (e, st) {
      debugPrint('Snapchat share: native failed ${e.code}\n$st');
      return ShareFailure(
        ShareFailureReason.launchFailed,
        userMessage: "Couldn't open Snapchat (${e.code}).",
      );
    } catch (e, st) {
      debugPrint('Snapchat share: unexpected: $e\n$st');
      return _failure;
    }
  }
}
