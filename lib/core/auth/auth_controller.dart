import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yakku/core/auth/auth_token_store.dart';
import 'package:yakku/core/auth/user_preferences.dart';
import 'package:yakku/data/datasources/auth_remote_data_source.dart';
import 'package:yakku/data/repositories/draft_poll_store.dart';
import 'package:yakku/data/repositories/feed_store.dart';
import 'package:yakku/data/repositories/my_cards_store.dart';
import 'package:yakku/data/models/auth/logout_request.dart';
import 'package:yakku/data/models/auth/send_otp_data.dart';
import 'package:yakku/data/models/auth/send_otp_request_model.dart';
import 'package:yakku/data/models/auth/verify_otp_request_model.dart';
import 'package:yakku/data/models/device/login_device_model.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required this.userPreferences,
    required AuthTokenStore tokenStore,
    required AuthRemoteDataSource authRemote,
    this._draftPolls,
    this._myCards,
    this._feed,
    bool isUserLogged = false,
    bool hasCompletedOnboarding = false,
    String? this._phoneNumber,
    String? this._displayName,
    String? this._currentPlanCode,
  }) : _tokenStore = tokenStore,
       _authRemote = authRemote,
       _isLoggedIn = isUserLogged,
       _hasCompletedOnboarding = hasCompletedOnboarding;

  final UserPreferences userPreferences;
  final AuthTokenStore _tokenStore;
  final AuthRemoteDataSource _authRemote;
  final DraftPollStore? _draftPolls;
  final MyCardsStore? _myCards;
  final FeedStore? _feed;

  /// Runs once at logout, while the tokens still work, to send work that has
  /// not reached the server yet (card deletes, fun-card saves and notification
  /// read marks made offline). Given a few
  /// seconds at most; the local data is wiped either way. Not used when the
  /// session is cleared for another reason (expired, account deleted).
  Future<void> Function()? beforeLogout;

  bool _isLoggedIn;
  bool _hasCompletedOnboarding;
  String? _phoneNumber;
  String? _displayName;
  String? _currentPlanCode;

  bool get isLoggedIn => _isLoggedIn;

  /// True after the user finishes or skips onboarding. Survives logout.
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  bool get canEnterApp => _isLoggedIn;
  String? get phoneNumber => _phoneNumber;
  String? get displayName => _displayName;
  String? get currentPlanCode => _currentPlanCode;

  Future<SendOtpData> sendOtp(String phoneNumber) {
    return _authRemote.sendOtp(SendOtpRequestModel(phoneNumber: phoneNumber));
  }

  Future<void> verifyOtp({
    required String phone,
    required String otp,
    LoginDeviceModel? device,
  }) async {
    final data = await _authRemote.verifyOtp(
      VerifyOtpRequestModel(phoneNumber: phone, otp: otp, device: device),
    );

    await _tokenStore.saveTokens(
      accessToken: data.auth.accessToken,
      refreshToken: data.auth.refreshToken,
    );

    await userPreferences.setIsUserLogged(true);

    final anonymousName = data.anonymousName.trim();
    if (anonymousName.isNotEmpty) {
      await userPreferences.setDisplayName(anonymousName);
      _displayName = anonymousName;
    } else {
      _displayName = null;
    }

    final planCode = data.currentPlanCode.trim();
    if (planCode.isNotEmpty) {
      await userPreferences.setCurrentPlanCode(planCode);
      _currentPlanCode = planCode;
    } else {
      _currentPlanCode = null;
    }

    _isLoggedIn = true;
    _phoneNumber = phone;
    notifyListeners();
  }

  /// Keeps the stored display name in step with the server after the user
  /// regenerates their anonymous name.
  Future<void> updateDisplayName(String displayName) async {
    if (displayName.isEmpty || displayName == _displayName) return;
    await userPreferences.setDisplayName(displayName);
    _displayName = displayName;
    notifyListeners();
  }

  /// Keeps the stored plan code in step after purchase / entitlement refresh.
  Future<void> updateCurrentPlanCode(String planCode) async {
    if (planCode.isEmpty || planCode == _currentPlanCode) return;
    await userPreferences.setCurrentPlanCode(planCode);
    _currentPlanCode = planCode;
    notifyListeners();
  }

  Future<void> logout() async {
    final refreshToken = _tokenStore.refreshToken;
    final accessToken = _tokenStore.accessToken;

    final flush = beforeLogout;
    if (flush != null) {
      try {
        await flush().timeout(const Duration(seconds: 4));
      } catch (_) {
        // Best effort: logout must not wait on, or fail because of, a sync.
      }
    }

    await clearLocalSession();

    if (refreshToken == null || refreshToken.isEmpty) return;

    unawaited(
      _logoutRemote(refreshToken: refreshToken, accessToken: accessToken),
    );
  }

  /// Marks onboarding done and keeps that choice on device across logout.
  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    await userPreferences.setHasCompletedOnboarding(true);
    notifyListeners();
  }

  /// Deletes the account on the server, then clears the local session so the
  /// router returns the user to the signed-out entry (sign-up once onboarding
  /// has been seen). Throws if the API call fails, in which case the user
  /// stays signed in.
  Future<void> deleteAccount() async {
    await _authRemote.deleteAccount(accessToken: _tokenStore.accessToken);
    await clearLocalSession();
  }

  Future<void> _logoutRemote({
    required String refreshToken,
    required String? accessToken,
  }) async {
    try {
      await _authRemote.logout(
        LogoutRequestModel(refreshToken: refreshToken),
        accessToken: accessToken,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[AUTH] Background logout failed: $error');
      }
    }
  }

  /// Clears tokens, prefs, local poll drafts and the My cards, Home and Activity copies without calling the logout API
  /// (e.g. after refresh failure).
  Future<void> clearLocalSession() async {
    final drafts = _draftPolls;
    if (drafts != null && drafts.isReady) {
      await drafts.clearAll();
    }
    final myCards = _myCards;
    if (myCards != null && myCards.isReady) {
      await myCards.clearAll();
    }
    final feed = _feed;
    if (feed != null && feed.isReady) {
      await feed.clearAll();
    }
    await _tokenStore.clear();
    await userPreferences.clearAuth();

    _isLoggedIn = false;
    _phoneNumber = null;
    _displayName = null;
    _currentPlanCode = null;
    notifyListeners();
  }

  /// Resolves session from prefs + secure tokens. Hydrates [tokenStore].
  /// Clears stale half-sessions (prefs without tokens or tokens without prefs).
  static Future<AuthSessionBootstrap> bootstrap({
    required UserPreferences userPreferences,
    required AuthTokenStore tokenStore,
  }) async {
    await tokenStore.hydrate();

    final isUserLogged = await userPreferences.getIsUserLogged();
    final hasTokens = tokenStore.hasSessionTokens;

    if (isUserLogged && hasTokens) {
      return AuthSessionBootstrap(
        isUserLogged: true,
        displayName: await userPreferences.getDisplayName(),
        currentPlanCode: await userPreferences.getCurrentPlanCode(),
      );
    }

    if (isUserLogged ||
        tokenStore.hasAccessToken ||
        tokenStore.hasRefreshToken) {
      await tokenStore.clear();
      await userPreferences.clearAuth();
      return const AuthSessionBootstrap(isUserLogged: false);
    }

    return const AuthSessionBootstrap(isUserLogged: false);
  }
}

class AuthSessionBootstrap {
  const AuthSessionBootstrap({
    required this.isUserLogged,
    this.displayName,
    this.currentPlanCode,
  });

  final bool isUserLogged;
  final String? displayName;
  final String? currentPlanCode;
}
