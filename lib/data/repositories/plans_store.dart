import 'package:flutter/foundation.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/core/storage/plans_local_storage.dart';
import 'package:yakku/data/datasources/user_remote_data_source.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';

/// The Yakku plans catalog and the user's current plan, for every screen that
/// shows them (You tab, plans sheet).
///
/// The data goes API -> device storage -> this store -> screens. Screens never
/// get an API result directly: [refresh] saves what the API returned, then
/// reads it back from storage and tells listeners. On start the saved copy is
/// shown straight away and refreshed in the background, so the plans also
/// show when the network is slow or off.
class PlansStore extends ChangeNotifier {
  PlansStore({
    required UserRemoteDataSource remote,
    required AuthController auth,
    PlansLocalStorage? storage,
    bool loadOnStart = true,
  }) : _remote = remote,
       _auth = auth,
       _storage = storage ?? PlansLocalStorage() {
    _wasLoggedIn = auth.isLoggedIn;
    auth.addListener(_onAuthChanged);
    _hydration = _reload();
    if (_wasLoggedIn && loadOnStart) refresh();
  }

  final UserRemoteDataSource _remote;
  final AuthController _auth;
  final PlansLocalStorage _storage;

  List<YakkuPlan> _catalog = const [];
  UserPlanResponse? _currentPlan;
  bool _loaded = false;
  bool _wasLoggedIn = false;
  bool _disposed = false;
  late final Future<void> _hydration;
  Future<bool>? _inFlight;

  /// Every plan the backend offers. Empty until something is saved.
  List<YakkuPlan> get catalog => _catalog;

  /// The signed-in user's plan; null when signed out or on no plan.
  UserPlanResponse? get currentPlan => _currentPlan;

  /// True once the saved copy has been read from the device.
  bool get loaded => _loaded;

  void _onAuthChanged() {
    final loggedIn = _auth.isLoggedIn;
    if (loggedIn == _wasLoggedIn) return;
    _wasLoggedIn = loggedIn;
    if (loggedIn) {
      refresh();
    } else {
      _clearCurrentPlan();
    }
  }

  Future<void> _clearCurrentPlan() async {
    await _storage.clearCurrentPlan();
    await _reload();
  }

  /// Reads the saved copy and tells listeners. The one place the UI data changes.
  Future<void> _reload() async {
    final catalog = await _storage.readCatalog();
    final plan = _auth.isLoggedIn ? await _storage.readCurrentPlan() : null;
    _catalog = catalog;
    _currentPlan = plan?.withLocalExpiry();
    _loaded = true;
    _notify();
  }

  /// Fetches the catalog and (when signed in) the current plan, saves them,
  /// and shows what was saved. Calls made while one is running share its
  /// result. A failure keeps what is already saved. Returns true when every
  /// request succeeded.
  Future<bool> refresh() {
    return _inFlight ??= _refresh().whenComplete(() => _inFlight = null);
  }

  /// Like [refresh] but only the catalog. For a caller that already fetched
  /// the profile and passes it to [applyProfile].
  Future<bool> refreshCatalog() async {
    await _hydration;
    final ok = await _fetchCatalog();
    await _reload();
    return ok;
  }

  Future<bool> _fetchCatalog() async {
    try {
      final plans = await _remote.listPlans();
      await _storage.writeCatalog(plans);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _refresh() async {
    await _hydration;
    var ok = await _fetchCatalog();

    if (_auth.isLoggedIn) {
      try {
        final me = await _remote.getMe();
        await _saveProfile(me);
      } catch (_) {
        ok = false;
      }
    }

    await _reload();
    return ok;
  }

  /// Saves the plan from a profile the caller already fetched (the You tab),
  /// so the plan is not requested twice.
  Future<void> applyProfile(UserProfileResponse me) async {
    await _hydration;
    await _saveProfile(me);
    await _reload();
  }

  Future<void> _saveProfile(UserProfileResponse me) async {
    // Signed out while the request was running: do not save the old user's plan.
    if (!_auth.isLoggedIn) return;
    await _storage.writeCurrentPlan(me.account.currentPlan);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
