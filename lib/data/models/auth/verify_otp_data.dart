import 'package:yakku/data/models/auth/token_response.dart';

/// `data` of `POST /api/v1/auth/verify`:
///
/// ```json
/// {
///   "purpose": "Registration",
///   "accountRestored": false,
///   "anonymousName": "QuietFox",
///   "currentPlanCode": "free",
///   "auth": { "accessToken": "...", "refreshToken": "..." }
/// }
/// ```
class VerifyOtpData {
  final String purpose;

  /// True when this login cancelled a pending account deletion.
  final bool accountRestored;

  /// The user's display name on the platform.
  final String anonymousName;

  /// Plan code currently on the account (free, yakku_lite, yakku_love).
  final String currentPlanCode;

  final TokenResponse auth;

  const VerifyOtpData({
    required this.purpose,
    required this.accountRestored,
    required this.anonymousName,
    required this.currentPlanCode,
    required this.auth,
  });

  factory VerifyOtpData.fromJson(Map<String, dynamic> json) {
    return VerifyOtpData(
      purpose: json['purpose'] as String? ?? '',
      accountRestored: json['accountRestored'] as bool? ?? false,
      anonymousName: json['anonymousName'] as String? ?? '',
      currentPlanCode: json['currentPlanCode'] as String? ?? '',
      auth: TokenResponse.fromJson(_asMap(json['auth'])),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  return value is Map<String, dynamic> ? value : const <String, dynamic>{};
}
