import 'package:flutter/material.dart';
import 'package:yakku/core/storage/account_settings_store.dart';
import 'package:yakku/presentation/app_scope.dart';

/// Requests the OS notification permission directly (no in-app dialog).
///
/// Kept as a static entry point for callers that used to push a custom screen.
abstract final class NotificationPermissionScreen {
  /// Prompts the system permission sheet only if this user still has to be asked.
  static Future<void> showIfNeeded(BuildContext context) async {
    final scope = AppScope.of(context);
    final registration = scope.deviceRegistration;
    final shouldPrompt = await registration.shouldPromptForPermission();
    if (!context.mounted) return;
    if (!shouldPrompt) {
      registration.syncDeviceInBackground();
      return;
    }

    final granted = await registration.applyAllowChoice();
    if (!context.mounted) return;
    try {
      final settings = await scope.userRemote.updateSettings(
        allowAskBack: granted,
      );
      await AccountSettingsStore().saveAllowAskBack(settings.allowAskBack);
    } catch (_) {
      // Settings can still be changed later; a failed sync must not block.
    }
  }
}
