import 'package:flutter/services.dart';

/// Outcome of a package-targeted PNG share to Instagram / WhatsApp / Snapchat /
/// Facebook.
enum ImageShareOutcome {
  /// The target app's share flow was opened with the image.
  opened,

  /// The target app is not installed (or cannot handle image shares).
  notInstalled,
}

/// App targets for [ImageShareChannel.shareImage]. Values match the native
/// MethodChannel contract and must not be renamed.
enum ImageShareTarget {
  instagram('instagram'),
  whatsapp('whatsapp'),
  snapchat('snapchat'),
  facebook('facebook');

  const ImageShareTarget(this.wireValue);
  final String wireValue;
}

/// Native bridge that shares a PNG into a specific installed app.
///
/// Android: `ACTION_SEND` + FileProvider + `setPackage`.
/// iOS: system share sheet after verifying the app scheme is available.
class ImageShareChannel {
  const ImageShareChannel();

  static const MethodChannel _channel = MethodChannel(
    'com.yakku.app/instagram_story',
  );

  /// [text], when given, is sent along as the image caption (Android only).
  Future<ImageShareOutcome> shareImage({
    required String imagePath,
    required ImageShareTarget target,
    String? text,
  }) async {
    final status = await _channel.invokeMethod<String>('shareImage', {
      'imagePath': imagePath,
      'target': target.wireValue,
      if (text != null) 'text': text,
    });
    return switch (status) {
      'opened' => ImageShareOutcome.opened,
      'notInstalled' => ImageShareOutcome.notInstalled,
      _ => throw PlatformException(
        code: 'unexpected_result',
        message: 'Unexpected native result: $status',
      ),
    };
  }
}
