import 'package:flutter/foundation.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';

/// The You tab header (name, cards made), kept on the device.
///
/// The You tab is rebuilt each time it is opened, so what it shows cannot
/// live in the screen. It lives here: the profile API result is saved to
/// storage by [apply], and the screen reads it back from this store. A new
/// screen then starts from the saved copy at once and never waits for the API.
class ProfileStore extends ChangeNotifier {
  ProfileStore({
    required AuthController auth,
    PreferenceStorageService? storage,
  }) : _auth = auth,
       _storage = storage ?? PreferenceStorageService() {
    _wasLoggedIn = auth.isLoggedIn;
    auth.addListener(_onAuthChanged);
    _hydration = _reload();
  }

  final AuthController _auth;
  final PreferenceStorageService _storage;

  String? _name;
  int _cardsMade = 0;
  int _votesCast = 0;
  bool _hasSaved = false;
  bool _wasLoggedIn = false;
  bool _disposed = false;
  late final Future<void> _hydration;

  /// The anonymous name from the last profile load; null if none is saved.
  String? get name => _name;

  /// Polls plus checks the user has made, as of the last profile load.
  int get cardsMade => _cardsMade;

  /// Votes the user cast on other people's cards, as of the last profile load.
  int get votesCast => _votesCast;

  /// True when a profile load is saved on the device, so the screen can show it.
  bool get hasSaved => _hasSaved;

  void _onAuthChanged() {
    final loggedIn = _auth.isLoggedIn;
    if (loggedIn == _wasLoggedIn) return;
    _wasLoggedIn = loggedIn;
    if (!loggedIn) _clear();
  }

  Future<void> _clear() async {
    await _storage.delete(StorageKeys.profileName);
    await _storage.delete(StorageKeys.profileCardsMade);
    await _storage.delete(StorageKeys.profileVotesCast);
    await _reload();
  }

  /// Reads the saved copy and tells listeners. The one place the data changes.
  Future<void> _reload() async {
    final name = await _storage.read(StorageKeys.profileName);
    final cards = await _storage.read(StorageKeys.profileCardsMade);
    final votes = await _storage.read(StorageKeys.profileVotesCast);
    final signedIn = _auth.isLoggedIn;
    _name = signedIn && name != null && name.trim().isNotEmpty
        ? name.trim()
        : null;
    _cardsMade = signedIn ? int.tryParse(cards ?? '') ?? 0 : 0;
    _votesCast = signedIn ? int.tryParse(votes ?? '') ?? 0 : 0;
    _hasSaved = signedIn && cards != null;
    if (!_disposed) notifyListeners();
  }

  /// Saves a name the user just changed, so it shows at once.
  Future<void> updateName(String name) async {
    await _hydration;
    if (!_auth.isLoggedIn) return;
    await _storage.update(StorageKeys.profileName, name);
    await _reload();
  }

  /// Saves a profile the API just returned, then shows what was saved.
  Future<void> apply(UserProfileResponse me) async {
    await _hydration;
    // Signed out while the request ran: do not save the old user's profile.
    if (!_auth.isLoggedIn) return;
    final name = me.profile.anonymousName.trim();
    if (name.isNotEmpty) {
      await _storage.update(StorageKeys.profileName, name);
    }
    await _storage.update(
      StorageKeys.profileCardsMade,
      me.stats.cardsMade.toString(),
    );
    await _storage.update(
      StorageKeys.profileVotesCast,
      me.stats.votesCast.toString(),
    );
    await _reload();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
