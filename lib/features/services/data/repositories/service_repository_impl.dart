import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/wash_service.dart';
import '../../domain/repositories/service_repository.dart';
import '../datasources/service_remote_datasource.dart';

final class ServiceRepositoryImpl implements ServiceRepository {
  ServiceRepositoryImpl(this._remote);

  final ServiceRemoteDataSource _remote;

  @override
  Future<Result<List<WashService>>> listForBranch(String branchId) async {
    try {
      final dtos = await _remote.listForBranch(branchId);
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
