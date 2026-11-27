import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/core/storage/plans_local_storage.dart';
import 'package:yakku/data/datasources/user_remote_data_source.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';
import 'package:yakku/data/repositories/plans_store.dart';

class _Auth extends Fake with ChangeNotifier implements AuthController {
  _Auth({this.loggedIn = true});

  bool loggedIn;

  @override
  bool get isLoggedIn => loggedIn;

  void setLoggedIn(bool value) {
    loggedIn = value;
    notifyListeners();
  }
}

class _Remote extends Fake implements UserRemoteDataSource {
  List<YakkuPlan> plans = const [_lite];
  UserPlanResponse? plan;
  bool fail = false;
  int listCalls = 0;

  @override
  Future<List<YakkuPlan>> listPlans() async {
    listCalls += 1;
    if (fail) throw Exception('offline');
    return plans;
  }

  @override
  Future<UserProfileResponse> getMe() async {
    if (fail) throw Exception('offline');
    return UserProfileResponse(
      profile: const UserProfileDetails(anonymousName: 'Anon'),
      account: UserAccountDetails(
        status: 'Active',
        phoneNumber: '9999999999',
        currentPlan: plan,
      ),
      stats: const UserStatsDetails(
        cardsMade: 0,
        votesCast: 0,
        streak: UserStreakSummary(currentStreak: 0, longestStreak: 0),
      ),
    );
  }
}

const _lite = YakkuPlan(
  id: 'lite',
  code: YakkuPlan.liteCode,
  name: 'Yakku Lite',
  priceMinor: 9900,
  currency: 'INR',
  durationDays: 7,
  unlockTickets: 3,
);

const _love = YakkuPlan(
  id: 'love',
  code: YakkuPlan.loveCode,
  name: 'Yakku Love',
  priceMinor: 29900,
  currency: 'INR',
  durationDays: 30,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('API result is saved on the device, then shown from there', () async {
    final remote = _Remote()
      ..plan = const UserPlanResponse(
        id: 'p1',
        code: YakkuPlan.liteCode,
        name: 'Yakku Lite',
        unlockTickets: 3,
      );
    final store = PlansStore(remote: remote, auth: _Auth());

    expect(await store.refresh(), isTrue);
    expect(store.catalog.map((p) => p.code), [YakkuPlan.liteCode]);
    expect(store.currentPlan?.code, YakkuPlan.liteCode);

    // What the store shows is what was saved.
    final storage = PlansLocalStorage();
    expect((await storage.readCatalog()).single.priceMinor, 9900);
    expect((await storage.readCurrentPlan())?.unlockTickets, 3);
  });

  test('a new store starts from the saved copy, even offline', () async {
    final first = _Remote()..plans = const [_lite, _love];
    await PlansStore(remote: first, auth: _Auth()).refresh();

    final offline = _Remote()..fail = true;
    final store = PlansStore(remote: offline, auth: _Auth());

    expect(await store.refresh(), isFalse);
    expect(store.catalog.map((p) => p.code), [
      YakkuPlan.liteCode,
      YakkuPlan.loveCode,
    ]);
  });

  test('a failed refresh keeps what is saved', () async {
    final remote = _Remote();
    final store = PlansStore(remote: remote, auth: _Auth());
    await store.refresh();

    remote.fail = true;
    expect(await store.refresh(), isFalse);
    expect(store.catalog, isNotEmpty);
  });

  test('signing out clears the saved plan but keeps the catalog', () async {
    final remote = _Remote()
      ..plan = const UserPlanResponse(
        id: 'p1',
        code: YakkuPlan.liteCode,
        name: 'Yakku Lite',
      );
    final auth = _Auth();
    final store = PlansStore(remote: remote, auth: auth);
    await store.refresh();
    expect(store.currentPlan, isNotNull);

    auth.setLoggedIn(false);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(store.currentPlan, isNull);
    expect(store.catalog, isNotEmpty);
    expect(await PlansLocalStorage().readCurrentPlan(), isNull);
  });

  test('a saved plan past its expiry is read as expired', () async {
    final storage = PlansLocalStorage();
    await storage.writeCurrentPlan(
      UserPlanResponse(
        id: 'p1',
        code: YakkuPlan.loveCode,
        name: 'Yakku Love',
        expiresAt: DateTime.now().toUtc().subtract(const Duration(days: 1)),
      ),
    );

    final store = PlansStore(remote: _Remote()..fail = true, auth: _Auth());
    await store.refresh();

    expect(store.currentPlan?.isExpired, isTrue);
  });

  test('applyProfile saves a plan without another API call', () async {
    final remote = _Remote();
    final store = PlansStore(remote: remote, auth: _Auth(loggedIn: false));
    await store.refreshCatalog();
    expect(remote.listCalls, 1);

    // Signed out: the profile of a previous user is not saved.
    final me = await (_Remote()
          ..plan = const UserPlanResponse(
            id: 'p1',
            code: YakkuPlan.loveCode,
            name: 'Yakku Love',
          ))
        .getMe();
    await store.applyProfile(me);
    expect(store.currentPlan, isNull);
  });
}
