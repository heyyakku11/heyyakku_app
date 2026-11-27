import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';

/// Device copy of the two switches on the Settings screen. The screen reads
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

  Future<bool?> readPushAllowed() {
    return _storage.readBool(StorageKeys.settingsPushAllowed);
  }

  Future<void> savePushAllowed(bool value) {
    return _storage.updateBool(StorageKeys.settingsPushAllowed, value);
  }
}
