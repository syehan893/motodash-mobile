import '../../../../core/result/result.dart';
import '../entities/job.dart';
import '../entities/job_status.dart';

abstract interface class JobRepository {
  Future<Result<List<WashJob>>> getQueue(String branchId);

  Future<Result<WashJob>> getJob(String id);

  Future<Result<WashJob>> createJob(CreateJobInput input);

  Future<Result<WashJob>> updateJob({
    required String jobId,
    List<String>? serviceIds,
    String? notes,
  });

  Future<Result<WashJob>> advanceStatus({
    required String jobId,
    required JobStatus toStatus,
  });

  Future<Result<List<WashJob>>> reorderQueue({
    required String branchId,
    required List<String> orderedJobIds,
  });

  Future<Result<WashJob?>> callNext(String branchId);

  Future<Result<WashJob>> completeWithCash({
    required String jobId,
    required int paidAmountIdr,
  });

  Future<Result<List<WashJob>>> myJobsToday({
    required String branchId,
    JobStatus? statusFilter,
  });
}
