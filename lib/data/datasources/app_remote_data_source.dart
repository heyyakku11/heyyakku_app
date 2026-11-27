import 'package:yakku/data/models/app/app_version_check_data.dart';

abstract class AppRemoteDataSource {
  /// Public launch check against `GET /api/v1/app/version`.
  Future<AppVersionCheckData> checkVersion({
    required String platform,
    required String version,
  });
}
