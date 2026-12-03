import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/service_models.dart';
import 'service_mock_data.dart';

abstract interface class ServiceRemoteDataSource {
  Future<List<WashServiceDto>> listForBranch(String branchId);
}

final class ServiceRemoteDataSourceImpl implements ServiceRemoteDataSource {
  ServiceRemoteDataSourceImpl(this._dio, {this.useMockOnly = false});

  final Dio _dio;
  final bool useMockOnly;

  @override
  Future<List<WashServiceDto>> listForBranch(String branchId) async {
    if (useMockOnly) return ServiceMockData.catalog;

    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.branchServices(branchId),
      );
      final raw = response.data;
      final list = switch (raw) {
        List items => items,
        Map map when map['data'] is List => map['data'] as List,
        _ => const <dynamic>[],
      };
      return list
          .whereType<Map>()
          .map((e) => WashServiceDto.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      if (_shouldFallback(e)) return ServiceMockData.catalog;
      throw _mapDio(e);
    }
  }

  bool _shouldFallback(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.response?.statusCode == 404;
  }

  Exception _mapDio(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return NetworkException(e.message ?? 'Network unavailable');
    }
    return ServerException(
      e.message ?? 'Server error',
      statusCode: e.response?.statusCode,
    );
  }
}
