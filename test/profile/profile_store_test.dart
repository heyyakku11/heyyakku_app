import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';
import 'package:yakku/data/repositories/profile_store.dart';

class _Auth extends Fake with ChangeNotifier implements AuthController {
  bool loggedIn = true;

  @override
  bool get isLoggedIn => loggedIn;

  void setLoggedIn(bool value) {
    loggedIn = value;
    notifyListeners();
  }
}

UserProfileResponse _me({
  String name = 'Moody Fox',
  int cards = 4,
  int votes = 9,
}) {
  return UserProfileResponse(
    profile: UserProfileDetails(anonymousName: name),
    account: const UserAccountDetails(),
    stats: UserStatsDetails(
      cardsMade: cards,
      votesCast: votes,
      streak: const UserStreakSummary(currentStreak: 0, longestStreak: 0),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing is saved before the first profile load', () async {
    final store = ProfileStore(auth: _Auth());
    await Future<void>.delayed(Duration.zero);

    expect(store.hasSaved, isFalse);
    expect(store.name, isNull);
    expect(store.cardsMade, 0);
  });

  test('an API profile is saved, and a new store starts from it', () async {
    final auth = _Auth();
    await ProfileStore(auth: auth).apply(_me());

    // A new store is what a rebuilt You tab sees: no API call needed.
    final reopened = ProfileStore(auth: auth);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(reopened.hasSaved, isTrue);
    expect(reopened.name, 'Moody Fox');
    expect(reopened.cardsMade, 4);
    expect(reopened.votesCast, 9);
  });

  test('signing out clears the saved profile', () async {
    final auth = _Auth();
    final store = ProfileStore(auth: auth);
    await store.apply(_me());
    expect(store.hasSaved, isTrue);

    auth.setLoggedIn(false);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(store.hasSaved, isFalse);
    expect(store.name, isNull);
    expect(store.cardsMade, 0);
    expect(store.votesCast, 0);
  });

  test('a profile that arrives after sign-out is not saved', () async {
    final auth = _Auth()..loggedIn = false;
    final store = ProfileStore(auth: auth);

    await store.apply(_me());

    expect(store.hasSaved, isFalse);
  });
}
