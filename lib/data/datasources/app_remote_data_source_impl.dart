import 'package:dio/dio.dart';
import 'package:yakku/core/network/api_routes.dart';
import 'package:yakku/data/datasources/app_remote_data_source.dart';
import 'package:yakku/data/models/app/app_version_check_data.dart';
import 'package:yakku/data/models/auth/api_response.dart';

class AppRemoteDataSourceImpl implements AppRemoteDataSource {
  AppRemoteDataSourceImpl(this.dio);

  final Dio dio;

  /// Render free-tier cold starts often exceed the default 30s client timeout.
  static const _versionCheckTimeout = Duration(seconds: 60);
  static const _maxAttempts = 3;

  @override
  Future<AppVersionCheckData> checkVersion({
    required String platform,
    required String version,
  }) async {
    Object? lastError;

    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      try {
        final response = await dio.get<Map<String, dynamic>>(
          ApiRoutes.appVersion,
          queryParameters: <String, dynamic>{
            'platform': platform,
            'version': version,
          },
          options: Options(
            connectTimeout: _versionCheckTimeout,
            sendTimeout: _versionCheckTimeout,
            receiveTimeout: _versionCheckTimeout,
          ),
        );

        final body = response.data;
        if (body == null) {
          throw StateError('Empty app version response');
        }

        final apiResponse = ApiResponse<AppVersionCheckData>.fromJson(
          body,
          (json) => AppVersionCheckData.fromJson(json as Map<String, dynamic>),
        );

        final data = apiResponse.data;
        if (!apiResponse.success || data == null) {
          throw StateError(apiResponse.message ?? 'App version check failed');
        }
        return data;
      } on DioException catch (error) {
        lastError = error;
        final retryable = error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.sendTimeout ||
            error.type == DioExceptionType.connectionError;
        if (!retryable || attempt == _maxAttempts) rethrow;
        await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
      }
    }

    throw StateError('App version check failed: $lastError');
  }
}
