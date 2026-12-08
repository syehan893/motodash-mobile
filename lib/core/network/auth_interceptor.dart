import 'package:dio/dio.dart';

import '../storage/secure_token_storage.dart';
import 'api_endpoints.dart';

typedef OnUnauthorized = Future<void> Function();

/// Attaches Bearer access token and attempts one refresh on 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureTokenStorage tokenStorage,
    required Dio refreshDio,
    this.onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _refreshDio = refreshDio;

  final SecureTokenStorage _tokenStorage;
  final Dio _refreshDio;
  final OnUnauthorized? onUnauthorized;

  bool _refreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra['skipAuth'] == true;
    if (!skipAuth) {
      final token = await _tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401 || _refreshing) {
      handler.next(err);
      return;
    }

    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await onUnauthorized?.call();
      handler.next(err);
      return;
    }

    try {
      _refreshing = true;
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );

      final data = response.data ?? const {};
      final access = data['accessToken'] as String?;
      final refresh = data['refreshToken'] as String? ?? refreshToken;

      if (access == null || access.isEmpty) {
        await _tokenStorage.clearTokens();
        await onUnauthorized?.call();
        handler.next(err);
        return;
      }

      await _tokenStorage.saveTokens(
        accessToken: access,
        refreshToken: refresh,
      );

      final request = err.requestOptions;
      request.headers['Authorization'] = 'Bearer $access';
      final clone = await _refreshDio.fetch<dynamic>(request);
      handler.resolve(clone);
    } on DioException catch (refreshError) {
      await _tokenStorage.clearTokens();
      await onUnauthorized?.call();
      handler.next(refreshError);
    } finally {
      _refreshing = false;
    }
  }
}
