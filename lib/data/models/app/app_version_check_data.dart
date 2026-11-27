/// `data` of `GET /api/v1/app/version`.
class AppVersionCheckData {
  const AppVersionCheckData({
    required this.platform,
    required this.currentVersion,
    required this.minSupportedVersion,
    required this.latestVersion,
    required this.updateRequired,
    required this.forceUpdate,
    required this.storeUrl,
    required this.message,
  });

  final String platform;
  final String currentVersion;
  final String minSupportedVersion;
  final String latestVersion;
  final bool updateRequired;
  final bool forceUpdate;
  final String storeUrl;
  final String message;

  factory AppVersionCheckData.fromJson(Map<String, dynamic> json) {
    return AppVersionCheckData(
      platform: json['platform'] as String? ?? '',
      currentVersion: json['currentVersion'] as String? ?? '',
      minSupportedVersion: json['minSupportedVersion'] as String? ?? '',
      latestVersion: json['latestVersion'] as String? ?? '',
      updateRequired: json['updateRequired'] as bool? ?? false,
      forceUpdate: json['forceUpdate'] as bool? ?? false,
      storeUrl: json['storeUrl'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}
