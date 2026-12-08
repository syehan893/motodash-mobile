import '../../../../core/result/result.dart';
import '../entities/branch.dart';

abstract interface class BranchRepository {
  Future<Result<List<Branch>>> listBranches();

  Future<Result<Branch>> getBranch(String id);
}
