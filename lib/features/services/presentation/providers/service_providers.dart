import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../branch/presentation/providers/branch_providers.dart';
import '../../data/datasources/service_remote_datasource.dart';
import '../../data/repositories/service_repository_impl.dart';
import '../../domain/entities/wash_service.dart';
import '../../domain/repositories/service_repository.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ServiceRepositoryImpl(
    ServiceRemoteDataSourceImpl(
      dio,
      useMockOnly: Env.forceMockApi,
    ),
  );
});

final branchServicesProvider = FutureProvider<List<WashService>>((ref) async {
  final branch = ref.watch(selectedBranchProvider);
  if (branch == null) return const [];

  final result =
      await ref.watch(serviceRepositoryProvider).listForBranch(branch.id);
  return result.fold(
    onSuccess: (services) => services,
    onFailure: (failure) => throw Exception(failure.message),
  );
});
