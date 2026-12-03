import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../branch/presentation/providers/branch_providers.dart';
import '../../../services/domain/entities/wash_service.dart';
import '../../data/datasources/job_remote_datasource.dart';
import '../../data/datasources/queue_realtime_client.dart';
import '../../data/repositories/job_repository_impl.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/repositories/job_repository.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return JobRepositoryImpl(
    JobRemoteDataSourceImpl(
      dio,
      useMockOnly: Env.forceMockApi,
    ),
  );
});

final queueRealtimeClientProvider = Provider<QueueRealtimeClient>((ref) {
  final client = QueueRealtimeClientImpl(
    tokenStorage: ref.watch(secureTokenStorageProvider),
    forcePolling: Env.forceMockApi,
  );
  ref.onDispose(client.dispose);
  return client;
});

/// Live queue for the selected branch (Socket.IO `/realtime` + poll fallback).
final queueProvider =
    StateNotifierProvider<QueueController, AsyncValue<List<WashJob>>>((ref) {
  final branch = ref.watch(selectedBranchProvider);
  final controller = QueueController(ref, branch?.id);
  ref.onDispose(controller.dispose);
  return controller;
});

final class QueueController extends StateNotifier<AsyncValue<List<WashJob>>> {
  QueueController(this._ref, this._branchId) : super(const AsyncLoading()) {
    if (_branchId == null) {
      state = const AsyncData([]);
      return;
    }
    // Paint from REST/mock immediately; realtime only drives subsequent ticks.
    unawaited(refresh());
    _listenRealtime();
  }

  final Ref _ref;
  final String? _branchId;
  StreamSubscription<QueueRealtimeEvent>? _sub;
  bool _busy = false;

  void _listenRealtime() {
    final client = _ref.read(queueRealtimeClientProvider);
    _sub = client.watch(_branchId!).listen(_onRealtime);
  }

  void _onRealtime(QueueRealtimeEvent event) {
    switch (event) {
      case QueueRealtimeSnapshot(:final branchId, :final jobs):
        if (branchId == _branchId) {
          state = AsyncData(jobs.map((e) => e.toEntity()).toList());
        }
      case QueueRealtimeJobPatch(:final branchId, :final job):
        if (branchId != _branchId) return;
        final entity = job.toEntity();
        _ref.invalidate(jobDetailProvider(entity.id));
        _ref.invalidate(myJobsTodayProvider);
        unawaited(refresh());
      case QueueRealtimeTick():
        unawaited(refresh());
    }
  }

  Future<void> refresh() async {
    final branchId = _branchId;
    if (branchId == null || _busy) return;
    _busy = true;
    try {
      final result = await _ref.read(jobRepositoryProvider).getQueue(branchId);
      if (!mounted) return;
      result.fold(
        onSuccess: (jobs) => state = AsyncData(jobs),
        onFailure: (f) {
          if (state.hasValue) return;
          state = AsyncError(Exception(f.message), StackTrace.current);
        },
      );
    } finally {
      _busy = false;
    }
  }

  Future<String?> callNext() async {
    final branchId = _branchId;
    if (branchId == null) return 'No branch selected';
    final result = await _ref.read(jobRepositoryProvider).callNext(branchId);
    final message = result.fold(
      onSuccess: (job) => job == null ? 'No waiting vehicles' : null,
      onFailure: (f) => f.message,
    );
    await refresh();
    return message;
  }

  /// Reorder WAITING jobs only (Nest contract).
  Future<String?> reorderWaiting(List<String> orderedWaitingIds) async {
    final branchId = _branchId;
    if (branchId == null) return 'No branch selected';
    final result = await _ref.read(jobRepositoryProvider).reorderQueue(
          branchId: branchId,
          orderedJobIds: orderedWaitingIds,
        );
    return result.fold(
      onSuccess: (jobs) {
        state = AsyncData(jobs);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }
}

final jobDetailProvider =
    FutureProvider.autoDispose.family<WashJob, String>((ref, jobId) async {
  final result = await ref.watch(jobRepositoryProvider).getJob(jobId);
  return result.fold(
    onSuccess: (job) => job,
    onFailure: (f) => throw Exception(f.message),
  );
});

final myJobsFilterProvider = StateProvider<JobStatus?>((ref) => null);

final myJobsTodayProvider =
    FutureProvider.autoDispose<List<WashJob>>((ref) async {
  final branch = ref.watch(selectedBranchProvider);
  if (branch == null) return const [];
  final filter = ref.watch(myJobsFilterProvider);
  final result = await ref.watch(jobRepositoryProvider).myJobsToday(
        branchId: branch.id,
        statusFilter: filter,
      );
  return result.fold(
    onSuccess: (jobs) => jobs,
    onFailure: (f) => throw Exception(f.message),
  );
});

final class CreateJobFormState {
  const CreateJobFormState({
    this.plateNumber = '',
    this.vehicleType = VehicleType.car,
    this.customerName = '',
    this.customerPhone = '',
    this.notes = '',
    this.serviceIds = const {},
    this.submitting = false,
    this.error,
  });

  final String plateNumber;
  final VehicleType vehicleType;
  final String customerName;
  final String customerPhone;
  final String notes;
  final Set<String> serviceIds;
  final bool submitting;
  final String? error;

  CreateJobFormState copyWith({
    String? plateNumber,
    VehicleType? vehicleType,
    String? customerName,
    String? customerPhone,
    String? notes,
    Set<String>? serviceIds,
    bool? submitting,
    String? error,
    bool clearError = false,
  }) {
    return CreateJobFormState(
      plateNumber: plateNumber ?? this.plateNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      notes: notes ?? this.notes,
      serviceIds: serviceIds ?? this.serviceIds,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final createJobFormProvider =
    StateNotifierProvider.autoDispose<CreateJobController, CreateJobFormState>(
  (ref) => CreateJobController(ref),
);

final class CreateJobController extends StateNotifier<CreateJobFormState> {
  CreateJobController(this._ref) : super(const CreateJobFormState());

  final Ref _ref;

  void setPlate(String v) =>
      state = state.copyWith(plateNumber: v, clearError: true);
  void setVehicle(VehicleType v) =>
      state = state.copyWith(vehicleType: v, serviceIds: {}, clearError: true);
  void setCustomerName(String v) => state = state.copyWith(customerName: v);
  void setCustomerPhone(String v) => state = state.copyWith(customerPhone: v);
  void setNotes(String v) => state = state.copyWith(notes: v);

  void toggleService(String id) {
    final next = {...state.serviceIds};
    if (!next.add(id)) next.remove(id);
    state = state.copyWith(serviceIds: next, clearError: true);
  }

  Future<WashJob?> submit() async {
    final branch = _ref.read(selectedBranchProvider);
    if (branch == null) {
      state = state.copyWith(error: 'Select a branch first');
      return null;
    }
    final plate = state.plateNumber.trim();
    if (plate.isEmpty) {
      state = state.copyWith(error: 'Plate number is required');
      return null;
    }
    if (state.serviceIds.isEmpty) {
      state = state.copyWith(error: 'Pick at least one service');
      return null;
    }

    state = state.copyWith(submitting: true, clearError: true);
    final result = await _ref.read(jobRepositoryProvider).createJob(
          CreateJobInput(
            branchId: branch.id,
            plateNumber: plate,
            vehicleType: state.vehicleType,
            customerName: state.customerName.trim().isEmpty
                ? null
                : state.customerName.trim(),
            customerPhone: state.customerPhone.trim().isEmpty
                ? null
                : state.customerPhone.trim(),
            notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
            serviceIds: state.serviceIds.toList(),
          ),
        );

    return result.fold(
      onSuccess: (job) {
        state = state.copyWith(submitting: false);
        unawaited(_ref.read(queueProvider.notifier).refresh());
        _ref.invalidate(myJobsTodayProvider);
        return job;
      },
      onFailure: (f) {
        state = state.copyWith(submitting: false, error: f.message);
        return null;
      },
    );
  }
}

final class JobActions {
  JobActions(this._ref);
  final Ref _ref;

  Future<String?> advance(String jobId, JobStatus to) async {
    final result = await _ref.read(jobRepositoryProvider).advanceStatus(
          jobId: jobId,
          toStatus: to,
        );
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(jobDetailProvider(jobId));
        unawaited(_ref.read(queueProvider.notifier).refresh());
        _ref.invalidate(myJobsTodayProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  Future<String?> updateServices({
    required String jobId,
    required List<String> serviceIds,
    String? notes,
  }) async {
    final result = await _ref.read(jobRepositoryProvider).updateJob(
          jobId: jobId,
          serviceIds: serviceIds,
          notes: notes,
        );
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(jobDetailProvider(jobId));
        unawaited(_ref.read(queueProvider.notifier).refresh());
        _ref.invalidate(myJobsTodayProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }

  Future<String?> completeCash(String jobId, int paidAmountIdr) async {
    final result = await _ref.read(jobRepositoryProvider).completeWithCash(
          jobId: jobId,
          paidAmountIdr: paidAmountIdr,
        );
    return result.fold(
      onSuccess: (_) {
        _ref.invalidate(jobDetailProvider(jobId));
        unawaited(_ref.read(queueProvider.notifier).refresh());
        _ref.invalidate(myJobsTodayProvider);
        return null;
      },
      onFailure: (f) => f.message,
    );
  }
}

final jobActionsProvider = Provider<JobActions>((ref) => JobActions(ref));
