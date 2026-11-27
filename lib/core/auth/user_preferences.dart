import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';

class UserPreferences {
  UserPreferences({PreferenceStorageService? storage})
    : _storage = storage ?? PreferenceStorageService();

  final PreferenceStorageService _storage;

  static const isUserLoggedKey = StorageKeys.isUserLogged;

  Future<bool> getIsUserLogged() async {
    return await _storage.readBool(StorageKeys.isUserLogged) ?? false;
  }

  Future<void> setIsUserLogged(bool value) async {
    await _storage.updateBool(StorageKeys.isUserLogged, value);
  }

  /// False until the user finishes or skips onboarding. Missing key means false.
  /// Not cleared by [clearAuth], so logout still opens sign-up.
  Future<bool> getHasCompletedOnboarding() async {
    return await _storage.readBool(StorageKeys.hasCompletedOnboarding) ?? false;
  }

  Future<void> setHasCompletedOnboarding(bool value) async {
    await _storage.updateBool(StorageKeys.hasCompletedOnboarding, value);
  }

  Future<String?> getDisplayName() async {
    return _storage.read(StorageKeys.displayName);
  }

  Future<void> setDisplayName(String displayName) async {
    await _storage.update(StorageKeys.displayName, displayName);
  }

  Future<String?> getCurrentPlanCode() async {
    return _storage.read(StorageKeys.currentPlanCode);
  }

  Future<void> setCurrentPlanCode(String planCode) async {
    await _storage.update(StorageKeys.currentPlanCode, planCode);
  }

  /// Whether the signed-in user asked to be notified when the community opens. Set from the login
  /// response and after tapping "Notify me"; false when never set.
  Future<bool> getCommunityNotifyRequested() async {
    return await _storage.readBool(StorageKeys.communityNotifyMe) ?? false;
  }

  Future<void> setCommunityNotifyRequested(bool value) async {
    await _storage.updateBool(StorageKeys.communityNotifyMe, value);
  }

  /// Drops the saved display name and plan code (a new login starts clean).
  Future<void> clearProfileIdentity() async {
    await _storage.delete(StorageKeys.displayName);
    await _storage.delete(StorageKeys.currentPlanCode);
  }

  Future<void> clearAuth() async {
    await clearProfileIdentity();
    // The saved plan belongs to this account; the public catalog stays.
    await _storage.delete(StorageKeys.currentPlanDetails);
    await _storage.delete(StorageKeys.profileName);
    await _storage.delete(StorageKeys.profileCardsMade);
    await _storage.delete(StorageKeys.profileVotesCast);
    await _storage.delete(StorageKeys.communityNotifyMe);
    await _storage.delete(StorageKeys.seenCardResultsCelebrations);
    await _storage.delete(StorageKeys.hideInstagramStoryTip);
    await _storage.delete(StorageKeys.settingsAllowAskBack);
    await _storage.delete(StorageKeys.settingsPushAllowed);
    await _storage.delete(StorageKeys.settingsSms);
    await _storage.delete(StorageKeys.settingsWhatsApp);
    await _storage.updateBool(StorageKeys.isUserLogged, false);
    // hasCompletedOnboarding is intentionally left set. Onboarding is once
    // per install, not once per account.
  }
}
