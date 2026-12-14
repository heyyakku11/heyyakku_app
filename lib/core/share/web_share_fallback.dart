import 'package:flutter/foundation.dart';
import 'package:yakku/core/share/share_result.dart';

/// Used when [appName] isn't installed: opens its website at [url] so the user
/// can still share there. A website can't receive the card image, only the
/// link. [linkCopied] tells the user to paste it when [url] doesn't carry it.
Future<ShareResult> openShareWebsite({
  required Future<bool> Function(Uri uri) launcher,
  required Uri url,
  required String appName,
  bool linkCopied = false,
}) async {
  try {
    if (await launcher(url)) {
      return ShareSuccess(
        feedbackMessage: linkCopied
            ? 'Link copied. Paste it on the $appName website.'
            : 'Opened the $appName website.',
      );
    }
  } catch (e) {
    debugPrint('$appName website failed to open: $e');
  }
  return ShareFailure(
    ShareFailureReason.launchFailed,
    userMessage: linkCopied
        ? "Couldn't open $appName. The link is copied."
        : "Couldn't open $appName. Try Copy link instead.",
  );
}
