import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';
import '../../config/env/app_env.dart';
import '../cache/cache_manager.dart';

final dioClientProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppEnv.apiBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(AuthInterceptor(dio));
  if (AppEnv.isDev) {
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  return dio;
});

/// Interceptor that fires [onUnauthorized] when the server returns 401.
/// Set [AuthInterceptor.onUnauthorized] from the auth notifier's build().
class AuthInterceptor extends Interceptor {
  final Dio _dio;
  AuthInterceptor(this._dio);

  static void Function()? onUnauthorized;
  bool _isRefreshing = false;
  final List<Completer<String?>> _refreshQueue = [];

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final requestPath = err.requestOptions.path;
      // Prevent infinite loop if the refresh request itself fails with 401
      if (requestPath.contains('/auth/refresh')) {
        onUnauthorized?.call();
        return handler.next(err);
      }

      final refreshToken = await CacheManager().getRefreshToken();
      if (refreshToken != null) {
        if (_isRefreshing) {
          // Queue this request and wait for the refresh process to complete
          final completer = Completer<String?>();
          _refreshQueue.add(completer);
          final newToken = await completer.future;
          if (newToken != null) {
            // Retry the original request with the new token
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer $newToken';
            try {
              final response = await _dio.fetch(options);
              return handler.resolve(response);
            } catch (e) {
              return handler.next(err);
            }
          } else {
            return handler.next(err);
          }
        }

        _isRefreshing = true;
        try {
          // Perform silent token refresh
          final refreshDio = Dio(BaseOptions(baseUrl: AppEnv.apiBaseUrl));
          final response = await refreshDio.post('/auth/refresh', data: {
            'refreshToken': refreshToken,
          });

          if (response.statusCode == 200 && response.data != null) {
            final data = response.data as Map<String, dynamic>;
            final newAccessToken = data['token'] as String;
            final newRefreshToken = data['refreshToken'] as String?;

            // Save new tokens to cache
            await CacheManager().saveJwt(newAccessToken);
            await CacheManager().saveAccessToken(newAccessToken);
            if (newRefreshToken != null) {
              await CacheManager().saveRefreshToken(newRefreshToken);
            }

            // Update default dio headers for future requests
            _dio.options.headers['Authorization'] = 'Bearer $newAccessToken';

            // Complete all queued requests with the new token
            for (final completer in _refreshQueue) {
              completer.complete(newAccessToken);
            }
            _refreshQueue.clear();
            _isRefreshing = false;

            // Retry the original request
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer $newAccessToken';
            final retryResponse = await _dio.fetch(options);
            return handler.resolve(retryResponse);
          }
        } catch (refreshErr) {
          // Refresh token is expired or invalid
          for (final completer in _refreshQueue) {
            completer.complete(null);
          }
          _refreshQueue.clear();
          _isRefreshing = false;

          await CacheManager().clearAuth();
          onUnauthorized?.call();
          return handler.next(err);
        }
      } else {
        // No refresh token available, force logout
        onUnauthorized?.call();
      }
    }
    handler.next(err);
  }
}
