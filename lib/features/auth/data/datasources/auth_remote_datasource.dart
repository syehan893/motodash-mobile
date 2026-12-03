import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/auth_models.dart';
import 'auth_mock_data.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionDto> login({
    required String identifier,
    required String password,
  });

  Future<UserDto> me();

  Future<void> logout();
}

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(
    this._dio, {
    this.useMockOnly = false,
    this.allowMockFallback = true,
  });

  final Dio _dio;
  final bool useMockOnly;
  final bool allowMockFallback;

  @override
  Future<AuthSessionDto> login({
    required String identifier,
    required String password,
  }) async {
    if (useMockOnly) {
      return _mockLogin(identifier, password);
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: {
          'identifier': identifier.trim(),
          'password': password,
        },
        options: Options(extra: {'skipAuth': true}),
      );
      return AuthSessionDto.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _mockLogin(identifier, password);
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<UserDto> me() async {
    if (useMockOnly) {
      throw const UnauthorizedException('Mock session — call restore via token');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
      return UserDto.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<void> logout() async {
    if (useMockOnly) return;
    try {
      await _dio.post<void>(ApiEndpoints.logout);
    } on DioException {
      // Best-effort logout against API.
    }
  }

  AuthSessionDto _mockLogin(String identifier, String password) {
    final session = AuthMockData.tryLogin(identifier, password);
    if (session == null) {
      throw const UnauthorizedException('Invalid email/phone or password');
    }
    return session;
  }

  bool _shouldFallback(DioException e) {
    if (!allowMockFallback) return false;
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.response?.statusCode == 404;
  }

  Exception _mapDio(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401 || status == 403) {
      final message = _extractMessage(e) ?? 'Invalid email/phone or password';
      return UnauthorizedException(message);
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return NetworkException(e.message ?? 'Network unavailable');
    }
    return ServerException(
      _extractMessage(e) ?? e.message ?? 'Server error',
      statusCode: status,
    );
  }

  String? _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      final message = data['message'];
      if (message is List) return message.join(', ');
      return message.toString();
    }
    return null;
  }
}
