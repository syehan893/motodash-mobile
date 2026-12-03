import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/demo_bootstrap.dart';
import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/branch_mock_data.dart';
import '../../data/datasources/branch_remote_datasource.dart';
import '../../data/repositories/branch_repository_impl.dart';
import '../../domain/entities/branch.dart';
import '../../domain/repositories/branch_repository.dart';

final branchRepositoryProvider = Provider<BranchRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final user = ref.watch(currentUserProvider);
  return BranchRepositoryImpl(
    BranchRemoteDataSourceImpl(
      dio,
      useMockOnly: Env.forceMockApi,
    ),
    allowedBranchIds: user?.branchIds,
  );
});

final branchesProvider = FutureProvider<List<Branch>>((ref) async {
  final repo = ref.watch(branchRepositoryProvider);
  final result = await repo.listBranches();
  return result.fold(
    onSuccess: (branches) => branches,
    onFailure: (failure) => throw Exception(failure.message),
  );
});

/// Resolves the persisted active branch after auth is known.
final activeBranchProvider =
    StateNotifierProvider<ActiveBranchController, AsyncValue<Branch?>>((ref) {
  ref.watch(currentUserProvider);
  return ActiveBranchController(ref);
});

final selectedBranchProvider = Provider<Branch?>((ref) {
  return ref.watch(activeBranchProvider).valueOrNull;
});

final class ActiveBranchController extends StateNotifier<AsyncValue<Branch?>> {
  ActiveBranchController(this._ref) : super(const AsyncLoading()) {
    _hydrate();
  }

  final Ref _ref;

  Future<void> _hydrate() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncData(null);
      return;
    }

    state = const AsyncLoading();

    if (isDemoBranch) {
      state = const AsyncData(null);
      return;
    }

    if (isDemoHome || isDemoWasher) {
      state = AsyncData(BranchMockData.branches.first.toEntity());
      return;
    }

    final stored =
        await _ref.read(secureTokenStorageProvider).readActiveBranchId();
    if (stored == null) {
      state = const AsyncData(null);
      return;
    }

    try {
      final branches = await _ref.read(branchesProvider.future);
      final match = branches.where((b) => b.id == stored);
      state = AsyncData(match.isEmpty ? null : match.first);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> select(Branch branch) async {
    state = AsyncData(branch);
    await _ref.read(secureTokenStorageProvider).saveActiveBranchId(branch.id);
  }

  Future<void> clear() async {
    state = const AsyncData(null);
    await _ref.read(secureTokenStorageProvider).clearActiveBranchId();
  }
}
