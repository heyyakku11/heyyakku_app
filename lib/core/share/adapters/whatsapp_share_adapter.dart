import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/share/image_share_channel.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/core/share/share_result.dart';
import 'package:yakku/core/share/story_image_service.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);
typedef PosterImageRenderer = Future<File> Function();
typedef ImageSharer =
    Future<ImageShareOutcome> Function({
      required String imagePath,
      required ImageShareTarget target,
    });

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

Future<ImageShareOutcome> _shareImageNatively({
  required String imagePath,
  required ImageShareTarget target,
}) => const ImageShareChannel().shareImage(imagePath: imagePath, target: target);

/// Opens WhatsApp with either a prefilled vote link (live cards) or the result
/// poster PNG (finished results).
class WhatsAppShareAdapter extends SharePlatformAdapter {
  const WhatsAppShareAdapter({
    ExternalUrlLauncher launcher = _launchExternally,
    this.renderPoster,
    ImageSharer imageSharer = _shareImageNatively,
  }) : _launcher = launcher,
       _imageSharer = imageSharer;

  final ExternalUrlLauncher _launcher;
  final ImageSharer _imageSharer;

  /// When set, shares the rendered poster image instead of the vote URL.
  final PosterImageRenderer? renderPoster;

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
      '${payload.question}\n\nVote here: ${payload.url}';

  static Uri buildUri(SharePayload payload) => Uri.parse(
    'https://wa.me/?text=${Uri.encodeComponent(formatMessage(payload))}',
  );

  @override
  Future<ShareResult> share(SharePayload payload) async {
    final render = renderPoster;
    if (render != null) {
      return _sharePoster(render);
    }
    try {
      final opened = await _launcher(buildUri(payload));
      return opened ? const ShareSuccess() : _failure;
    } catch (e) {
      debugPrint('WhatsApp share failed: $e');
      return _failure;
    }
  }

  Future<ShareResult> _sharePoster(PosterImageRenderer render) async {
    try {
      final image = await render();
      final outcome = await _imageSharer(
        imagePath: image.path,
        target: ImageShareTarget.whatsapp,
      );
      return switch (outcome) {
        ImageShareOutcome.opened => const ShareSuccess(),
        ImageShareOutcome.notInstalled => const ShareFailure(
          ShareFailureReason.launchFailed,
          userMessage: "WhatsApp isn't installed.",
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
