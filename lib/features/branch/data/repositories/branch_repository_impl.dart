import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/branch.dart';
import '../../domain/repositories/branch_repository.dart';
import '../datasources/branch_remote_datasource.dart';

final class BranchRepositoryImpl implements BranchRepository {
  BranchRepositoryImpl(this._remote, {this.allowedBranchIds});

  final BranchRemoteDataSource _remote;
  final List<String>? allowedBranchIds;

  @override
  Future<Result<List<Branch>>> listBranches() async {
    try {
      final dtos = await _remote.listBranches(allowedIds: allowedBranchIds);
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
  Future<Result<Branch>> getBranch(String id) async {
    try {
      final dto = await _remote.getBranch(id);
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }
}
