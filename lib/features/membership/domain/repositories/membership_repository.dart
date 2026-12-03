import '../../../../core/result/result.dart';
import '../entities/membership.dart';

abstract interface class MembershipRepository {
  Future<Result<List<MembershipPackage>>> listPackages();

  Future<Result<MembershipPackage>> createPackage(CreatePackageInput input);

  Future<Result<MembershipPackage>> updatePackage({
    required String id,
    String? name,
    int? priceIdr,
    int? visitQuota,
    int? durationDays,
    List<String>? applicableServiceNames,
    bool? isActive,
  });

  Future<Result<void>> deactivatePackage(String id);

  Future<Result<List<Membership>>> listBranchMemberships(String branchId);

  Future<Result<Membership>> issueMembership(IssueMembershipInput input);

  Future<Result<Membership>> updateMembership({
    required String id,
    String? customerName,
    String? customerPhone,
    int? visitsRemaining,
    DateTime? expiresAt,
    bool? isActive,
  });

  Future<Result<void>> cancelMembership(String id);

  Future<Result<List<MembershipLookupResult>>> lookup({
    required String branchId,
    String? code,
    String? phone,
  });

  Future<Result<ApplyMembershipResult>> applyToJob({
    required String jobId,
    String? code,
    String? phone,
    String? membershipId,
  });
}
