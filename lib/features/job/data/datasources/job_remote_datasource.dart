import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../services/domain/entities/wash_service.dart';
import '../../domain/entities/job_status.dart';
import '../models/job_models.dart';
import 'job_mock_store.dart';

abstract interface class JobRemoteDataSource {
  Future<List<JobDto>> getQueue(String branchId);
  Future<JobDto> getJob(String id);
  Future<JobDto> createJob({
    required String branchId,
    required String plateNumber,
    required VehicleType vehicleType,
    String? customerName,
    String? customerPhone,
    String? notes,
    List<String> serviceIds,
  });
  Future<JobDto> updateJob({
    required String jobId,
    List<String>? serviceIds,
    String? notes,
  });
  Future<JobDto> advanceStatus({
    required String jobId,
    required JobStatus toStatus,
  });
  Future<List<JobDto>> reorderQueue({
    required String branchId,
    required List<String> orderedJobIds,
  });
  Future<JobDto?> callNext(String branchId);
  Future<JobDto> completeWithCash({
    required String jobId,
    required int paidAmountIdr,
  });
  Future<List<JobDto>> myJobsToday({
    required String branchId,
    JobStatus? statusFilter,
  });
}

final class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  JobRemoteDataSourceImpl(
    this._dio, {
    this.useMockOnly = false,
    JobMockStore? store,
  }) : _store = store ?? JobMockStore.instance;

  final Dio _dio;
  final bool useMockOnly;
  final JobMockStore _store;

  @override
  Future<List<JobDto>> getQueue(String branchId) async {
    if (useMockOnly) return _store.queue(branchId);
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.branchQueue(branchId),
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      if (_shouldFallback(e)) return _store.queue(branchId);
      throw _mapDio(e);
    }
  }

  @override
  Future<JobDto> getJob(String id) async {
    if (useMockOnly) {
      final job = _store.byId(id);
      if (job == null) {
        throw const ServerException('Job not found', statusCode: 404);
      }
      return job;
    }
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.job(id));
      return JobDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        final job = _store.byId(id);
        if (job == null) {
          throw const ServerException('Job not found', statusCode: 404);
        }
        return job;
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<JobDto> createJob({
    required String branchId,
    required String plateNumber,
    required VehicleType vehicleType,
    String? customerName,
    String? customerPhone,
    String? notes,
    List<String> serviceIds = const [],
  }) async {
    if (useMockOnly) {
      return _store.create(
        branchId: branchId,
        plateNumber: plateNumber,
        vehicleType: vehicleType,
        customerName: customerName,
        customerPhone: customerPhone,
        notes: notes,
        serviceIds: serviceIds,
      );
    }
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.branchJobs(branchId),
        data: {
          'plateNumber': plateNumber,
          'vehicleType':
              vehicleType == VehicleType.motorcycle ? 'MOTORCYCLE' : 'CAR',
          if (customerName != null) 'customerName': customerName,
          if (customerPhone != null) 'customerPhone': customerPhone,
          if (notes != null) 'notes': notes,
          'serviceIds': serviceIds,
        },
      );
      return JobDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.create(
          branchId: branchId,
          plateNumber: plateNumber,
          vehicleType: vehicleType,
          customerName: customerName,
          customerPhone: customerPhone,
          notes: notes,
          serviceIds: serviceIds,
        );
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<JobDto> updateJob({
    required String jobId,
    List<String>? serviceIds,
    String? notes,
  }) async {
    if (useMockOnly) {
      return _store.update(jobId: jobId, serviceIds: serviceIds, notes: notes);
    }
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.jobServices(jobId),
        data: {
          if (serviceIds != null) 'serviceIds': serviceIds,
          if (notes != null) 'notes': notes,
        },
      );
      return JobDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.update(
          jobId: jobId,
          serviceIds: serviceIds,
          notes: notes,
        );
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<JobDto> advanceStatus({
    required String jobId,
    required JobStatus toStatus,
  }) async {
    if (useMockOnly) return _store.advance(jobId, toStatus);
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.jobStatus(jobId),
        data: {'toStatus': toStatus.apiValue},
      );
      return JobDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) return _store.advance(jobId, toStatus);
      throw _mapDio(e);
    }
  }

  @override
  Future<List<JobDto>> reorderQueue({
    required String branchId,
    required List<String> orderedJobIds,
  }) async {
    if (useMockOnly) {
      return _store.reorder(branchId, orderedJobIds);
    }
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.branchQueueReorder(branchId),
        data: {'orderedJobIds': orderedJobIds},
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.reorder(branchId, orderedJobIds);
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<JobDto?> callNext(String branchId) async {
    if (useMockOnly) return _store.callNext(branchId);
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.branchQueueCallNext(branchId),
      );
      if (response.data == null) return null;
      final map = _unwrapMap(response.data);
      if (map.isEmpty) return null;
      return JobDto.fromJson(map);
    } on DioException catch (e) {
      // Nest returns 404 when no WAITING job — not a mock-fallback case.
      if (e.response?.statusCode == 404) return null;
      if (_shouldFallback(e, includeNotFound: false)) {
        return _store.callNext(branchId);
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<JobDto> completeWithCash({
    required String jobId,
    required int paidAmountIdr,
  }) async {
    if (useMockOnly) {
      return _store.completeCash(jobId, paidAmountIdr);
    }
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.jobStatus(jobId),
        data: {
          'toStatus': JobStatus.completed.apiValue,
          'paidAmountCents': paidAmountIdr,
        },
      );
      return JobDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.completeCash(jobId, paidAmountIdr);
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<List<JobDto>> myJobsToday({
    required String branchId,
    JobStatus? statusFilter,
  }) async {
    if (useMockOnly) {
      return _store.mineToday(branchId, status: statusFilter);
    }
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.jobsMyToday,
        queryParameters: {
          'branchId': branchId,
          if (statusFilter != null) 'status': statusFilter.apiValue,
        },
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.mineToday(branchId, status: statusFilter);
      }
      throw _mapDio(e);
    }
  }

  List<JobDto> _parseList(dynamic raw) {
    final list = switch (raw) {
      List items => items,
      Map map when map['data'] is List => map['data'] as List,
      Map map when map['jobs'] is List => map['jobs'] as List,
      Map map when map['queue'] is List => map['queue'] as List,
      _ => const <dynamic>[],
    };
    return list
        .whereType<Map>()
        .map((e) => JobDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map) {
      if (raw['data'] is Map) {
        return Map<String, dynamic>.from(raw['data'] as Map);
      }
      return Map<String, dynamic>.from(raw);
    }
    return {};
  }

  bool _shouldFallback(DioException e, {bool includeNotFound = true}) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return true;
    }
    if (includeNotFound && e.response?.statusCode == 404) return true;
    return false;
  }

  Exception _mapDio(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return NetworkException(e.message ?? 'Network unavailable');
    }
    final code = e.response?.statusCode;
    final data = e.response?.data;
    String message = e.message ?? 'Server error';
    if (data is Map) {
      final err = data['message'] ?? data['error'] ?? data['code'];
      if (err is String && err.isNotEmpty) message = err;
      if (err is List && err.isNotEmpty) message = err.first.toString();
    }
    if (code == 409) {
      return ServerException(message, statusCode: code);
    }
    return ServerException(message, statusCode: code);
  }
}
