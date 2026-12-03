import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/branch_models.dart';
import 'branch_mock_data.dart';

abstract interface class BranchRemoteDataSource {
  Future<List<BranchDto>> listBranches({List<String>? allowedIds});

  Future<BranchDto> getBranch(String id);
}

final class BranchRemoteDataSourceImpl implements BranchRemoteDataSource {
  BranchRemoteDataSourceImpl(this._dio, {this.useMockOnly = false});

  final Dio _dio;
  final bool useMockOnly;

  @override
  Future<List<BranchDto>> listBranches({List<String>? allowedIds}) async {
    if (useMockOnly) {
      return BranchMockData.forUser(allowedIds ?? const []);
    }

    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.branches);
      final raw = response.data;
      final list = switch (raw) {
        List items => items,
        Map map when map['data'] is List => map['data'] as List,
        _ => const <dynamic>[],
      };
      final branches = list
          .whereType<Map>()
          .map((e) => BranchDto.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (allowedIds == null || allowedIds.isEmpty) return branches;
      return branches.where((b) => allowedIds.contains(b.id)).toList();
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return BranchMockData.forUser(allowedIds ?? const []);
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<BranchDto> getBranch(String id) async {
    if (useMockOnly) {
      return BranchMockData.branches.firstWhere(
        (b) => b.id == id,
        orElse: () => throw const ServerException('Branch not found', statusCode: 404),
      );
    }

    try {
      final response =
          await _dio.get<Map<String, dynamic>>(ApiEndpoints.branch(id));
      return BranchDto.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return BranchMockData.branches.firstWhere((b) => b.id == id);
      }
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
