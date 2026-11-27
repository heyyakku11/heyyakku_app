import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yakku/core/auth/auth_token_store.dart';
import 'package:yakku/core/auth/token_refresh_service.dart';
import 'package:yakku/core/network/api_exception.dart';
import 'package:yakku/core/network/api_performance_interceptor.dart';
import 'package:yakku/core/network/api_routes.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';

typedef SessionExpiredCallback = Future<void> Function();

/// Attaches Bearer tokens from [AuthTokenStore], rotates them **before** use
/// when the JWT is expired / near expiry, and still recovers from 401s.
///
/// Retry policy: at most one refresh-driven retry per request (`auth_retried`).
/// Concurrent refreshes share one flight via [TokenRefreshService].
/// Uses [Interceptor] (not [QueuedInterceptor]) so a post-refresh retry that
/// still returns 401 cannot deadlock the interceptor error queue.
///
/// Network / timeout failures never clear the session — the user stays logged
/// in and the app stays active while offline.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required AuthTokenStore tokenStore,
    required TokenRefreshService tokenRefreshService,
    required SessionExpiredCallback onSessionExpired,
  }) : _dio = dio,
       _tokenStore = tokenStore,
       _tokenRefreshService = tokenRefreshService,
       _onSessionExpired = onSessionExpired;

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  final TokenRefreshService _tokenRefreshService;
  final SessionExpiredCallback _onSessionExpired;

  static const _retriedKey = 'auth_retried';

  static final _skipAuthPaths = <String>{
    ApiRoutes.sendOtp,
    ApiRoutes.verifyOtp,
    ApiRoutes.refresh,
  };

  bool _shouldSkipAuth(RequestOptions options) {
    final path = options.path;
    return _skipAuthPaths.any((route) => path.contains(route));
  }

  /// True for offline / timeout — keep the session; do not force logout.
  static bool _isTransientConnectivityFailure(Object error) {
    final kind = DioErrorMapper.map(error).kind;
    if (kind == ApiErrorKind.connection || kind == ApiErrorKind.timeout) {
      return true;
    }
    if (error is DioException) {
      final cause = error.error;
      if (cause is SocketException || cause is TimeoutException) {
        return true;
      }
    }
    return false;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_shouldSkipAuth(options)) {
      if (!_tokenStore.isHydrated) {
        await _tokenStore.hydrate();
      }

      try {
        final accessToken = await _tokenRefreshService.ensureFreshAccessToken();
        if (accessToken != null && accessToken.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
      } catch (error) {
        if (kDebugMode) {
          debugPrint('[AUTH] Proactive refresh failed: $error');
        }
        if (_isTransientConnectivityFailure(error)) {
          // Stay logged in offline: send the cached access token if we have one.
          final cached = _tokenStore.accessToken;
          if (cached != null && cached.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $cached';
          }
          handler.next(options);
          return;
        }
        await _onSessionExpired();
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
            error: error,
            message: 'Session expired. Please sign in again.',
          ),
        );
        return;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final request = err.requestOptions;
    final alreadyRetried = request.extra[_retriedKey] == true;

    if (statusCode != 401 || alreadyRetried || _shouldSkipAuth(request)) {
      handler.next(err);
      return;
    }

    // Requests sent without a session have nothing to refresh: surface the 401.
    if (!_tokenStore.hasAccessToken && !_tokenStore.hasRefreshToken) {
      handler.next(err);
      return;
    }

    if (kDebugMode) {
      debugPrint('[AUTH] Access token rejected');
    }

    final requestToken = AuthTokenStore.bearerFromAuthorizationHeader(
      request.headers['Authorization'],
    );
    final currentToken = _tokenStore.accessToken;

    // Another queued 401 already refreshed — reuse new token, no second refresh.
    if (currentToken != null &&
        currentToken.isNotEmpty &&
        currentToken != requestToken) {
      try {
        if (kDebugMode) {
          debugPrint('[AUTH] Using freshly refreshed access token');
          debugPrint('[API] Retrying original request');
        }
        ApiPerformanceInterceptor.markRetryStarted(request);
        request.headers['Authorization'] = 'Bearer $currentToken';
        request.extra[_retriedKey] = true;
        final response = await _dio.fetch<dynamic>(request);
        handler.resolve(response);
      } catch (retryError) {
        handler.next(retryError is DioException ? retryError : err);
      }
      return;
    }

    try {
      if (kDebugMode) {
        debugPrint('[AUTH] Refresh started');
      }
      final refreshStarted = DateTime.now().millisecondsSinceEpoch;
      final tokens = await _tokenRefreshService.refresh();
      final refreshMs = DateTime.now().millisecondsSinceEpoch - refreshStarted;
      ApiPerformanceInterceptor.markRefreshDuration(request, refreshMs);

      if (kDebugMode) {
        debugPrint('[API] Retrying original request');
      }
      ApiPerformanceInterceptor.markRetryStarted(request);
      request.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      request.extra[_retriedKey] = true;

      try {
        final response = await _dio.fetch<dynamic>(request);
        handler.resolve(response);
      } on DioException catch (retryError) {
        // Refresh succeeded but retry failed — do not refresh again.
        handler.next(retryError);
      }
    } catch (error) {
      // Only end the session on real auth failure — never on offline / timeout.
      if (!_isTransientConnectivityFailure(error)) {
        await _onSessionExpired();
      } else if (kDebugMode) {
        debugPrint('[AUTH] Refresh failed offline — keeping session: $error');
      }
      handler.next(err);
    }
  }
}
