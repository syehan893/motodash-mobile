import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/membership.dart';
import '../../domain/repositories/membership_repository.dart';
import '../datasources/membership_remote_datasource.dart';
import '../models/membership_models.dart';

final class MembershipRepositoryImpl implements MembershipRepository {
  MembershipRepositoryImpl(this._remote);

  final MembershipRemoteDataSource _remote;

  @override
  Future<Result<List<MembershipPackage>>> listPackages() async {
    try {
      final dtos = await _remote.listPackages();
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
  Future<Result<MembershipPackage>> createPackage(
    CreatePackageInput input,
  ) async {
    try {
      final dto = await _remote.createPackage(input);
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
  Future<Result<MembershipPackage>> updatePackage({
    required String id,
    String? name,
    int? priceIdr,
    int? visitQuota,
    int? durationDays,
    List<String>? applicableServiceNames,
    bool? isActive,
  }) async {
    try {
      final dto = await _remote.updatePackage(
        id: id,
        name: name,
        priceIdr: priceIdr,
        visitQuota: visitQuota,
        durationDays: durationDays,
        applicableServiceNames: applicableServiceNames,
        isActive: isActive,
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
  Future<Result<void>> deactivatePackage(String id) async {
    try {
      await _remote.deactivatePackage(id);
      return const Success(null);
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Membership>>> listBranchMemberships(
    String branchId,
  ) async {
    try {
      final dtos = await _remote.listBranchMemberships(branchId);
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
  Future<Result<Membership>> issueMembership(
    IssueMembershipInput input,
  ) async {
    try {
      final dto = await _remote.issueMembership(input);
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
  Future<Result<Membership>> updateMembership({
    required String id,
    String? customerName,
    String? customerPhone,
    int? visitsRemaining,
    DateTime? expiresAt,
    bool? isActive,
  }) async {
    try {
      final dto = await _remote.updateMembership(
        id: id,
        customerName: customerName,
        customerPhone: customerPhone,
        visitsRemaining: visitsRemaining,
        expiresAt: expiresAt,
        isActive: isActive,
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
  Future<Result<void>> cancelMembership(String id) async {
    try {
      await _remote.cancelMembership(id);
      return const Success(null);
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<MembershipLookupResult>>> lookup({
    required String branchId,
    String? code,
    String? phone,
  }) async {
    try {
      final rows = await _remote.lookup(
        branchId: branchId,
        code: code,
        phone: phone,
      );
      return Success(
        rows
            .map(
              (r) => MembershipLookupResult(
                membership: r.membership.toEntity(),
                remaining: r.remaining.toEntity(),
              ),
            )
            .toList(),
      );
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<ApplyMembershipResult>> applyToJob({
    required String jobId,
    String? code,
    String? phone,
    String? membershipId,
  }) async {
    try {
      final raw = await _remote.applyToJob(
        jobId: jobId,
        code: code,
        phone: phone,
        membershipId: membershipId,
      );
      final covered = switch (raw['coveredCents']) {
        int v => v,
        num v => v.toInt(),
        _ => 0,
      };
      final payable = switch (raw['payableCents']) {
        int v => v,
        num v => v.toInt(),
        _ => covered,
      };
      final names = switch (raw['coveredServiceNames']) {
        List list => list.map((e) => e.toString()).toList(),
        _ => const <String>[],
      };
      Membership? membership;
      if (raw['membership'] is Map) {
        membership = MembershipDto.fromJson(
          Map<String, dynamic>.from(raw['membership'] as Map),
        ).toEntity();
      }
      final jobMap = raw['job'];
      final resolvedJobId = jobMap is Map
          ? (jobMap['id']?.toString() ?? jobId)
          : jobId;
      return Success(
        ApplyMembershipResult(
          jobId: resolvedJobId,
          payableIdr: payable,
          coveredIdr: covered,
          coveredServiceNames: names,
          membership: membership,
        ),
      );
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
}
