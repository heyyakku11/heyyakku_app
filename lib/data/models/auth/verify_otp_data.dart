import 'package:yakku/data/models/auth/token_response.dart';

/// `data` of `POST /api/v1/auth/verify`:
///
/// ```json
/// {
///   "isNewUser": false,
///   "auth": { "accessToken": "...", "refreshToken": "..." }
/// }
/// ```
///
/// The profile (anonymous name, plan, stats) is not part of this response;
/// it is loaded from `GET /api/v1/users`.
class VerifyOtpData {
  /// True when this verify created the account, false when an existing
  /// account signed in.
  final bool isNewUser;

  final TokenResponse auth;

  const VerifyOtpData({required this.isNewUser, required this.auth});

  factory VerifyOtpData.fromJson(Map<String, dynamic> json) {
    return VerifyOtpData(
      isNewUser: json['isNewUser'] as bool? ?? false,
      auth: TokenResponse.fromJson(_asMap(json['auth'])),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  return value is Map<String, dynamic> ? value : const <String, dynamic>{};
}
