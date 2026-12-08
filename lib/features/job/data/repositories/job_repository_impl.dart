import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/repositories/job_repository.dart';
import '../datasources/job_remote_datasource.dart';

final class JobRepositoryImpl implements JobRepository {
  JobRepositoryImpl(this._remote);

  final JobRemoteDataSource _remote;

  @override
  Future<Result<List<WashJob>>> getQueue(String branchId) async {
    try {
      final dtos = await _remote.getQueue(branchId);
      return Success(dtos.map((e) => e.toEntity()).toList());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<WashJob>> getJob(String id) async {
    try {
      final dto = await _remote.getJob(id);
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<WashJob>> createJob(CreateJobInput input) async {
    try {
      final dto = await _remote.createJob(
        branchId: input.branchId,
        plateNumber: input.plateNumber,
        vehicleType: input.vehicleType,
        customerName: input.customerName,
        customerPhone: input.customerPhone,
        notes: input.notes,
        serviceIds: input.serviceIds,
      );
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } on StateError catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<WashJob>> updateJob({
    required String jobId,
    List<String>? serviceIds,
    String? notes,
  }) async {
    try {
      final dto = await _remote.updateJob(
        jobId: jobId,
        serviceIds: serviceIds,
        notes: notes,
      );
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } on StateError catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<WashJob>> advanceStatus({
    required String jobId,
    required JobStatus toStatus,
  }) async {
    try {
      final dto = await _remote.advanceStatus(
        jobId: jobId,
        toStatus: toStatus,
      );
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } on StateError catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<WashJob>>> reorderQueue({
    required String branchId,
    required List<String> orderedJobIds,
  }) async {
    try {
      final dtos = await _remote.reorderQueue(
        branchId: branchId,
        orderedJobIds: orderedJobIds,
      );
      return Success(dtos.map((e) => e.toEntity()).toList());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<WashJob?>> callNext(String branchId) async {
    try {
      final dto = await _remote.callNext(branchId);
      return Success(dto?.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } on StateError catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<WashJob>> completeWithCash({
    required String jobId,
    required int paidAmountIdr,
  }) async {
    try {
      final dto = await _remote.completeWithCash(
        jobId: jobId,
        paidAmountIdr: paidAmountIdr,
      );
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } on StateError catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<WashJob>>> myJobsToday({
    required String branchId,
    JobStatus? statusFilter,
  }) async {
    try {
      final dtos = await _remote.myJobsToday(
        branchId: branchId,
        statusFilter: statusFilter,
      );
      return Success(dtos.map((e) => e.toEntity()).toList());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }
}
