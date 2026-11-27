import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yakku/core/auth/user_preferences.dart';
import 'package:yakku/core/storage/card_results_celebration_store.dart';
import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'onboarding flag defaults to false and stays true after logout',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = UserPreferences();

      expect(await prefs.getHasCompletedOnboarding(), isFalse);

      await prefs.setHasCompletedOnboarding(true);
      await prefs.setIsUserLogged(true);
      await prefs.clearAuth();

      expect(await prefs.getIsUserLogged(), isFalse);
      expect(await prefs.getHasCompletedOnboarding(), isTrue);
    },
  );

  test('clearAuth resets celebrated card results', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.seenCardResultsCelebrations: <String>['card-a'],
    });
    final prefs = UserPreferences();
    final celebrations = CardResultsCelebrationStore();

    expect(await celebrations.hasSeen('card-a'), isTrue);
    await prefs.clearAuth();
    expect(await celebrations.hasSeen('card-a'), isFalse);
  });

  test('clearAuth resets Instagram story tip hide flag', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.hideInstagramStoryTip: true,
    });
    final prefs = UserPreferences();
    final storage = PreferenceStorageService();

    expect(
      await storage.readBool(StorageKeys.hideInstagramStoryTip),
      isTrue,
    );
    await prefs.clearAuth();
    expect(
      await storage.readBool(StorageKeys.hideInstagramStoryTip),
      isNull,
    );
  });
}
