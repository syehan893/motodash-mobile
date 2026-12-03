import '../../../../core/result/result.dart';
import '../entities/wash_service.dart';

abstract interface class ServiceRepository {
  Future<Result<List<WashService>>> listForBranch(String branchId);
}
