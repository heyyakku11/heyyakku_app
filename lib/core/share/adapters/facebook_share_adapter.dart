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

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);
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
}) =>
    const ImageShareChannel().shareImage(imagePath: imagePath, target: target);

/// Opens Facebook's share dialog with a link (live cards) or the result poster.
class FacebookShareAdapter extends SharePlatformAdapter {
  const FacebookShareAdapter({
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
    userMessage: "Couldn't open Facebook. Try Copy link instead.",
  );

  @override
  SharePlatformId get id => const SharePlatformId('facebook');
  @override
  String get displayName => 'Facebook';
  @override
  IconData get icon => Icons.facebook;
  @override
  Color get brandColor => const Color(0xFF1877F2);

  static Uri buildUri(SharePayload payload) => Uri.parse(
    'https://www.facebook.com/sharer/sharer.php'
    '?u=${Uri.encodeComponent(payload.url.toString())}',
  );

  @override
  Future<ShareResult> share(SharePayload payload) async {
    final render = renderPoster;
    if (render != null) {
      return _sharePoster(payload, render);
    }
    try {
      final opened = await _launcher(buildUri(payload));
      return opened ? const ShareSuccess() : _failure;
    } catch (e) {
      debugPrint('Facebook share failed: $e');
      return _failure;
    }
  }

  Future<ShareResult> _sharePoster(
    SharePayload payload,
    PosterImageRenderer render,
  ) async {
    try {
      final image = await render();
      final outcome = await _imageSharer(
        imagePath: image.path,
        target: ImageShareTarget.facebook,
      );
      return switch (outcome) {
        ImageShareOutcome.opened => const ShareSuccess(),
        ImageShareOutcome.notInstalled => await openShareWebsite(
          launcher: _launcher,
          url: buildUri(payload),
          appName: displayName,
        ),
      };
    } on StoryImageException catch (e, st) {
      debugPrint('Facebook share: poster failed: $e\n$st');
      return const ShareFailure(
        ShareFailureReason.unknown,
        userMessage: "Couldn't create the share image.",
      );
    } on PlatformException catch (e, st) {
      debugPrint('Facebook share: native failed ${e.code}\n$st');
      return ShareFailure(
        ShareFailureReason.launchFailed,
        userMessage: "Couldn't open Facebook (${e.code}).",
      );
    } catch (e, st) {
      debugPrint('Facebook share: unexpected: $e\n$st');
      return _failure;
    }
  }
}
