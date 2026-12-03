import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../branch/presentation/providers/branch_providers.dart';
import '../../../job/presentation/providers/job_providers.dart';
import '../../data/datasources/membership_remote_datasource.dart';
import '../../data/repositories/membership_repository_impl.dart';
import '../../domain/entities/membership.dart';
import '../../domain/repositories/membership_repository.dart';

final membershipRepositoryProvider = Provider<MembershipRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return MembershipRepositoryImpl(
    MembershipRemoteDataSourceImpl(
      dio,
      useMockOnly: Env.forceMockApi,
    ),
  );
});

final membershipPackagesProvider =
    FutureProvider.autoDispose<List<MembershipPackage>>((ref) async {
  final result = await ref.watch(membershipRepositoryProvider).listPackages();
  return result.fold(
    onSuccess: (packages) => packages,
    onFailure: (f) => throw Exception(f.message),
  );
});

final branchMembershipsProvider =
    FutureProvider.autoDispose<List<Membership>>((ref) async {
  final branch = ref.watch(selectedBranchProvider);
  if (branch == null) return const [];
  final result = await ref
      .watch(membershipRepositoryProvider)
      .listBranchMemberships(branch.id);
  return result.fold(
    onSuccess: (rows) => rows,
    onFailure: (f) => throw Exception(f.message),
  );
});

final class MembershipActions {
  MembershipActions(this._ref);
  final Ref _ref;

  MembershipRepository get _repo => _ref.read(membershipRepositoryProvider);

  Future<String?> createPackage(CreatePackageInput input) async {
    final result = await _repo.createPackage(input);
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(membershipPackagesProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  Future<String?> deactivatePackage(String id) async {
    final result = await _repo.deactivatePackage(id);
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(membershipPackagesProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  Future<String?> issue(IssueMembershipInput input) async {
    final result = await _repo.issueMembership(input);
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(branchMembershipsProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  Future<String?> cancel(String id) async {
    final result = await _repo.cancelMembership(id);
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(branchMembershipsProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  Future<ResultWrap<List<MembershipLookupResult>>> lookup({
    required String branchId,
    String? code,
    String? phone,
  }) async {
    final result = await _repo.lookup(
      branchId: branchId,
      code: code,
      phone: phone,
    );
    return result.fold(
      onSuccess: (rows) => ResultWrap.ok(rows),
      onFailure: (f) => ResultWrap.err(f.message),
    );
  }

  Future<ResultWrap<ApplyMembershipResult>> applyToJob({
    required String jobId,
    String? code,
    String? phone,
    String? membershipId,
  }) async {
    final result = await _repo.applyToJob(
      jobId: jobId,
      code: code,
      phone: phone,
      membershipId: membershipId,
    );
    return result.fold(
      onSuccess: (applied) {
        _ref.invalidate(jobDetailProvider(jobId));
        return ResultWrap.ok(applied);
      },
      onFailure: (f) => ResultWrap.err(f.message),
    );
  }
}

final membershipActionsProvider =
    Provider<MembershipActions>((ref) => MembershipActions(ref));

/// Tiny result wrapper for UI without importing domain Result.
final class ResultWrap<T> {
  const ResultWrap._({this.value, this.error});
  factory ResultWrap.ok(T value) => ResultWrap._(value: value);
  factory ResultWrap.err(String error) => ResultWrap._(error: error);

  final T? value;
  final String? error;
  bool get isOk => error == null;
}
