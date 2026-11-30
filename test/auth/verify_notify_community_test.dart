import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/core/auth/auth_token_store.dart';
import 'package:yakku/core/auth/user_preferences.dart';
import 'package:yakku/data/datasources/auth_remote_data_source.dart';
import 'package:yakku/data/models/auth/api_response.dart';
import 'package:yakku/data/models/auth/verify_otp_data.dart';
import 'package:yakku/data/models/auth/verify_otp_request_model.dart';

String _verifyBody({required bool? notifyToCommunity}) => jsonEncode({
  'success': true,
  'message': 'Login successful',
  'data': {
    'isNewUser': false,
    'notifyToCommunity': ?notifyToCommunity,
    'auth': {'accessToken': 'access', 'refreshToken': 'refresh'},
  },
  'errors': null,
  'meta': null,
});

class _FakeAuthRemote extends Fake implements AuthRemoteDataSource {
  _FakeAuthRemote(this.body);

  final String body;

  @override
  Future<VerifyOtpData> verifyOtp(VerifyOtpRequestModel request) async {
    final parsed = ApiResponse<VerifyOtpData>.fromJson(
      jsonDecode(body) as Map<String, dynamic>,
      (json) => VerifyOtpData.fromJson(json as Map<String, dynamic>),
    );
    return parsed.data!;
  }
}

class _FakeTokens extends Fake implements AuthTokenStore {
  @override
  String? get accessToken => null;

  @override
  String? get refreshToken => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clear() async {}
}

Future<UserPreferences> _login(String body) async {
  final prefs = UserPreferences();
  final auth = AuthController(
    userPreferences: prefs,
    tokenStore: _FakeTokens(),
    authRemote: _FakeAuthRemote(body),
  );
  await auth.verifyOtp(phone: '9999999999', otp: '123456');
  return prefs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('verify response with notifyToCommunity true saves the flag', () async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await _login(_verifyBody(notifyToCommunity: true));

    expect(await prefs.getCommunityNotifyRequested(), isTrue);
  });

  test('verify response with notifyToCommunity false saves false', () async {
    SharedPreferences.setMockInitialValues({'communityNotifyMe': true});

    final prefs = await _login(_verifyBody(notifyToCommunity: false));

    expect(await prefs.getCommunityNotifyRequested(), isFalse);
  });

  test('verify response without the field saves false', () async {
    SharedPreferences.setMockInitialValues({'communityNotifyMe': true});

    final prefs = await _login(_verifyBody(notifyToCommunity: null));

    expect(await prefs.getCommunityNotifyRequested(), isFalse);
  });
}
