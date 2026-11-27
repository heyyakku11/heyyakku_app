import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';

/// Device copy of the switches on the Settings screen. The screen reads
/// only from here; a read of `null` means the value was never loaded from the
/// server, so the caller fetches it once and saves it. Deleted on logout by
/// `UserPreferences.clearAuth`.
class AccountSettingsStore {
  AccountSettingsStore({PreferenceStorageService? storage})
    : _storage = storage ?? PreferenceStorageService();

  final PreferenceStorageService _storage;

  Future<bool?> readAllowAskBack() {
    return _storage.readBool(StorageKeys.settingsAllowAskBack);
  }

  Future<void> saveAllowAskBack(bool value) {
    return _storage.updateBool(StorageKeys.settingsAllowAskBack, value);
  }

  Future<bool?> readSms() => _storage.readBool(StorageKeys.settingsSms);

  Future<void> saveSms(bool value) {
    return _storage.updateBool(StorageKeys.settingsSms, value);
  }

  Future<bool?> readWhatsApp() {
    return _storage.readBool(StorageKeys.settingsWhatsApp);
  }

  Future<void> saveWhatsApp(bool value) {
    return _storage.updateBool(StorageKeys.settingsWhatsApp, value);
  }

  /// Saves every permission the server returned.
  Future<void> savePermissions(UserPermissions permissions) async {
    await saveAllowAskBack(permissions.allowAskBack);
    await saveSms(permissions.sms);
    await saveWhatsApp(permissions.whatsApp);
  }

  Future<bool?> readPushAllowed() {
    return _storage.readBool(StorageKeys.settingsPushAllowed);
  }

  Future<void> savePushAllowed(bool value) {
    return _storage.updateBool(StorageKeys.settingsPushAllowed, value);
  }
}
