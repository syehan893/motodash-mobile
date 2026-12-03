import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../job/data/datasources/job_mock_store.dart';
import '../../domain/entities/membership.dart';
import '../models/membership_models.dart';
import 'membership_mock_store.dart';

abstract interface class MembershipRemoteDataSource {
  Future<List<MembershipPackageDto>> listPackages();
  Future<MembershipPackageDto> createPackage(CreatePackageInput input);
  Future<MembershipPackageDto> updatePackage({
    required String id,
    String? name,
    int? priceIdr,
    int? visitQuota,
    int? durationDays,
    List<String>? applicableServiceNames,
    bool? isActive,
  });
  Future<void> deactivatePackage(String id);
  Future<List<MembershipDto>> listBranchMemberships(String branchId);
  Future<MembershipDto> issueMembership(IssueMembershipInput input);
  Future<MembershipDto> updateMembership({
    required String id,
    String? customerName,
    String? customerPhone,
    int? visitsRemaining,
    DateTime? expiresAt,
    bool? isActive,
  });
  Future<void> cancelMembership(String id);
  Future<List<({MembershipDto membership, MembershipRemainingDto remaining})>>
      lookup({
    required String branchId,
    String? code,
    String? phone,
  });
  Future<Map<String, dynamic>> applyToJob({
    required String jobId,
    String? code,
    String? phone,
    String? membershipId,
  });
}

final class MembershipRemoteDataSourceImpl
    implements MembershipRemoteDataSource {
  MembershipRemoteDataSourceImpl(
    this._dio, {
    this.useMockOnly = false,
    MembershipMockStore? store,
  }) : _store = store ?? MembershipMockStore.instance;

  final Dio _dio;
  final bool useMockOnly;
  final MembershipMockStore _store;

  @override
  Future<List<MembershipPackageDto>> listPackages() async {
    if (useMockOnly) return _store.packages();
    try {
      final response =
          await _dio.get<dynamic>(ApiEndpoints.membershipPackages);
      return _parsePackages(response.data);
    } on DioException catch (e) {
      if (_shouldFallback(e)) return _store.packages();
      throw _mapDio(e);
    }
  }

  @override
  Future<MembershipPackageDto> createPackage(CreatePackageInput input) async {
    if (useMockOnly) {
      return _store.createPackage(
        name: input.name,
        type: input.type,
        priceIdr: input.priceIdr,
        visitQuota: input.visitQuota,
        durationDays: input.durationDays,
        applicableServiceNames: input.applicableServiceNames,
      );
    }
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.membershipPackages,
        data: {
          'name': input.name,
          'type': input.type.apiValue,
          'priceCents': input.priceIdr,
          if (input.visitQuota != null) 'visitQuota': input.visitQuota,
          if (input.durationDays != null) 'durationDays': input.durationDays,
          'applicableServiceNames': input.applicableServiceNames,
        },
      );
      return MembershipPackageDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.createPackage(
          name: input.name,
          type: input.type,
          priceIdr: input.priceIdr,
          visitQuota: input.visitQuota,
          durationDays: input.durationDays,
          applicableServiceNames: input.applicableServiceNames,
        );
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<MembershipPackageDto> updatePackage({
    required String id,
    String? name,
    int? priceIdr,
    int? visitQuota,
    int? durationDays,
    List<String>? applicableServiceNames,
    bool? isActive,
  }) async {
    if (useMockOnly) {
      return _store.updatePackage(
        id: id,
        name: name,
        priceIdr: priceIdr,
        visitQuota: visitQuota,
        durationDays: durationDays,
        applicableServiceNames: applicableServiceNames,
        isActive: isActive,
      );
    }
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.membershipPackage(id),
        data: {
          if (name != null) 'name': name,
          if (priceIdr != null) 'priceCents': priceIdr,
          if (visitQuota != null) 'visitQuota': visitQuota,
          if (durationDays != null) 'durationDays': durationDays,
          if (applicableServiceNames != null)
            'applicableServiceNames': applicableServiceNames,
          if (isActive != null) 'isActive': isActive,
        },
      );
      return MembershipPackageDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.updatePackage(
          id: id,
          name: name,
          priceIdr: priceIdr,
          visitQuota: visitQuota,
          durationDays: durationDays,
          applicableServiceNames: applicableServiceNames,
          isActive: isActive,
        );
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<void> deactivatePackage(String id) async {
    if (useMockOnly) {
      _store.deactivatePackage(id);
      return;
    }
    try {
      await _dio.delete<dynamic>(ApiEndpoints.membershipPackage(id));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        _store.deactivatePackage(id);
        return;
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<List<MembershipDto>> listBranchMemberships(String branchId) async {
    if (useMockOnly) return _store.branchMemberships(branchId);
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.branchMemberships(branchId),
      );
      return _parseMemberships(response.data);
    } on DioException catch (e) {
      if (_shouldFallback(e)) return _store.branchMemberships(branchId);
      throw _mapDio(e);
    }
  }

  @override
  Future<MembershipDto> issueMembership(IssueMembershipInput input) async {
    if (useMockOnly) {
      return _store.issue(
        packageId: input.packageId,
        branchId: input.branchId,
        customerName: input.customerName,
        customerPhone: input.customerPhone,
        code: input.code,
      );
    }
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.memberships,
        data: {
          'packageId': input.packageId,
          'branchId': input.branchId,
          if (input.customerName != null) 'customerName': input.customerName,
          if (input.customerPhone != null) 'customerPhone': input.customerPhone,
          if (input.code != null) 'code': input.code,
        },
      );
      return MembershipDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.issue(
          packageId: input.packageId,
          branchId: input.branchId,
          customerName: input.customerName,
          customerPhone: input.customerPhone,
          code: input.code,
        );
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<MembershipDto> updateMembership({
    required String id,
    String? customerName,
    String? customerPhone,
    int? visitsRemaining,
    DateTime? expiresAt,
    bool? isActive,
  }) async {
    if (useMockOnly) {
      return _store.updateMembership(
        id: id,
        customerName: customerName,
        customerPhone: customerPhone,
        visitsRemaining: visitsRemaining,
        expiresAt: expiresAt,
        isActive: isActive,
      );
    }
    try {
      final response = await _dio.patch<dynamic>(
        ApiEndpoints.membership(id),
        data: {
          if (customerName != null) 'customerName': customerName,
          if (customerPhone != null) 'customerPhone': customerPhone,
          if (visitsRemaining != null) 'visitsRemaining': visitsRemaining,
          if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
          if (isActive != null) 'isActive': isActive,
        },
      );
      return MembershipDto.fromJson(_unwrapMap(response.data));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.updateMembership(
          id: id,
          customerName: customerName,
          customerPhone: customerPhone,
          visitsRemaining: visitsRemaining,
          expiresAt: expiresAt,
          isActive: isActive,
        );
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<void> cancelMembership(String id) async {
    if (useMockOnly) {
      _store.cancel(id);
      return;
    }
    try {
      await _dio.post<dynamic>(ApiEndpoints.membershipCancel(id));
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        _store.cancel(id);
        return;
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<List<({MembershipDto membership, MembershipRemainingDto remaining})>>
      lookup({
    required String branchId,
    String? code,
    String? phone,
  }) async {
    if (useMockOnly) {
      return _store.lookup(branchId: branchId, code: code, phone: phone);
    }
    try {
      final response = await _dio.get<dynamic>(
        ApiEndpoints.branchMembershipLookup(branchId),
        queryParameters: {
          if (code != null && code.isNotEmpty) 'code': code,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
        },
      );
      final list = switch (response.data) {
        List items => items,
        Map map when map['data'] is List => map['data'] as List,
        _ => const <dynamic>[],
      };
      return list.whereType<Map>().map((raw) {
        final map = Map<String, dynamic>.from(raw);
        final membershipRaw = map['membership'] is Map
            ? Map<String, dynamic>.from(map['membership'] as Map)
            : map;
        final remainingRaw = map['remaining'] is Map
            ? Map<String, dynamic>.from(map['remaining'] as Map)
            : <String, dynamic>{};
        return (
          membership: MembershipDto.fromJson(membershipRaw),
          remaining: MembershipRemainingDto.fromJson(remainingRaw),
        );
      }).toList();
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _store.lookup(branchId: branchId, code: code, phone: phone);
      }
      throw _mapDio(e);
    }
  }

  @override
  Future<Map<String, dynamic>> applyToJob({
    required String jobId,
    String? code,
    String? phone,
    String? membershipId,
  }) async {
    if (useMockOnly) {
      return _mockApply(
        jobId: jobId,
        code: code,
        phone: phone,
        membershipId: membershipId,
      );
    }
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.jobMembership(jobId),
        data: {
          if (code != null) 'code': code,
          if (phone != null) 'phone': phone,
          if (membershipId != null) 'membershipId': membershipId,
        },
      );
      return _unwrapMap(response.data);
    } on DioException catch (e) {
      if (_shouldFallback(e)) {
        return _mockApply(
          jobId: jobId,
          code: code,
          phone: phone,
          membershipId: membershipId,
        );
      }
      throw _mapDio(e);
    }
  }

  Map<String, dynamic> _mockApply({
    required String jobId,
    String? code,
    String? phone,
    String? membershipId,
  }) {
    final jobs = JobMockStore.instance;
    final job = jobs.byId(jobId);
    if (job == null) throw StateError('Job not found');

    MembershipDto? match;
    if (membershipId != null) {
      try {
        match = _store.branchMemberships(job.branchId).firstWhere(
              (m) => m.id == membershipId,
            );
      } catch (_) {}
    }
    if (match == null) {
      final found = _store.lookup(
        branchId: job.branchId,
        code: code,
        phone: phone,
      );
      if (found.isEmpty) throw StateError('Membership not found');
      match = found.first.membership;
    }
    if (!(match.remaining?.usable ?? match.isActive)) {
      throw StateError('Membership is not usable');
    }

    final pkg = _store.packages().firstWhere(
          (p) => p.id == match!.packageId,
          orElse: () => _store.packages().first,
        );
    final coveredNames = pkg.applicableServiceNames;
    var covered = 0;
    if (coveredNames.isEmpty) {
      covered = job.totalIdr;
    } else {
      for (final line in job.services) {
        if (coveredNames.any(
          (n) => n.toLowerCase() == line.name.toLowerCase(),
        )) {
          covered += line.priceIdr;
        }
      }
    }
    final updated = jobs.applyMembership(
      jobId: jobId,
      membershipId: match.id,
      coveredCents: covered,
      coveredServiceNames: coveredNames,
    );
    return {
      'job': updated.toJson()
        ..['payableCents'] = updated.payableIdr
        ..['membershipId'] = match.id,
      'membership': match.toJson(),
      'remainingBeforeApply': {
        'visitsRemaining': match.visitsRemaining,
        'expiresAt': match.expiresAt?.toIso8601String(),
      },
      'coveredCents': covered,
      'payableCents': updated.payableIdr ?? (job.totalIdr - covered),
      'coveredServiceNames': coveredNames,
    };
  }

  List<MembershipPackageDto> _parsePackages(dynamic raw) {
    final list = switch (raw) {
      List items => items,
      Map map when map['data'] is List => map['data'] as List,
      _ => const <dynamic>[],
    };
    return list
        .whereType<Map>()
        .map((e) =>
            MembershipPackageDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<MembershipDto> _parseMemberships(dynamic raw) {
    final list = switch (raw) {
      List items => items,
      Map map when map['data'] is List => map['data'] as List,
      _ => const <dynamic>[],
    };
    return list
        .whereType<Map>()
        .map((e) => MembershipDto.fromJson(Map<String, dynamic>.from(e)))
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
    final data = e.response?.data;
    String message = e.message ?? 'Server error';
    if (data is Map) {
      final err = data['message'] ?? data['error'];
      if (err is String) message = err;
      if (err is List && err.isNotEmpty) message = err.first.toString();
    }
    return ServerException(message, statusCode: e.response?.statusCode);
  }
}
