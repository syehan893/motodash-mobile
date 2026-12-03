import 'package:equatable/equatable.dart';

enum MembershipPackageType { visitBased, durationUnlimited }

extension MembershipPackageTypeApi on MembershipPackageType {
  String get apiValue => switch (this) {
        MembershipPackageType.visitBased => 'VISIT_BASED',
        MembershipPackageType.durationUnlimited => 'DURATION_UNLIMITED',
      };

  String get label => switch (this) {
        MembershipPackageType.visitBased => 'Visit-based',
        MembershipPackageType.durationUnlimited => 'Unlimited (duration)',
      };

  static MembershipPackageType fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'VISIT_BASED':
        return MembershipPackageType.visitBased;
      case 'DURATION_UNLIMITED':
        return MembershipPackageType.durationUnlimited;
      default:
        throw FormatException('Unknown package type: $value');
    }
  }
}

final class MembershipPackage extends Equatable {
  const MembershipPackage({
    required this.id,
    required this.name,
    required this.type,
    required this.priceIdr,
    this.visitQuota,
    this.durationDays,
    this.applicableServiceNames = const [],
    this.isActive = true,
  });

  final String id;
  final String name;
  final MembershipPackageType type;
  final int priceIdr;
  final int? visitQuota;
  final int? durationDays;
  final List<String> applicableServiceNames;
  final bool isActive;

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        priceIdr,
        visitQuota,
        durationDays,
        applicableServiceNames,
        isActive,
      ];
}

final class MembershipRemaining extends Equatable {
  const MembershipRemaining({
    this.visitsRemaining,
    this.expiresAt,
    this.isExpired = false,
    this.usable = true,
  });

  final int? visitsRemaining;
  final DateTime? expiresAt;
  final bool isExpired;
  final bool usable;

  @override
  List<Object?> get props => [visitsRemaining, expiresAt, isExpired, usable];
}

final class Membership extends Equatable {
  const Membership({
    required this.id,
    required this.branchId,
    required this.packageId,
    required this.code,
    required this.isActive,
    this.packageName,
    this.packageType,
    this.customerName,
    this.customerPhone,
    this.visitsRemaining,
    this.expiresAt,
    this.remaining,
  });

  final String id;
  final String branchId;
  final String packageId;
  final String? packageName;
  final MembershipPackageType? packageType;
  final String code;
  final String? customerName;
  final String? customerPhone;
  final bool isActive;
  final int? visitsRemaining;
  final DateTime? expiresAt;
  final MembershipRemaining? remaining;

  @override
  List<Object?> get props => [
        id,
        branchId,
        packageId,
        packageName,
        packageType,
        code,
        customerName,
        customerPhone,
        isActive,
        visitsRemaining,
        expiresAt,
        remaining,
      ];
}

final class MembershipLookupResult extends Equatable {
  const MembershipLookupResult({
    required this.membership,
    required this.remaining,
  });

  final Membership membership;
  final MembershipRemaining remaining;

  @override
  List<Object?> get props => [membership, remaining];
}

final class ApplyMembershipResult extends Equatable {
  const ApplyMembershipResult({
    required this.jobId,
    required this.payableIdr,
    required this.coveredIdr,
    required this.coveredServiceNames,
    this.membership,
  });

  final String jobId;
  final int payableIdr;
  final int coveredIdr;
  final List<String> coveredServiceNames;
  final Membership? membership;

  @override
  List<Object?> get props =>
      [jobId, payableIdr, coveredIdr, coveredServiceNames, membership];
}

final class CreatePackageInput {
  const CreatePackageInput({
    required this.name,
    required this.type,
    required this.priceIdr,
    this.visitQuota,
    this.durationDays,
    this.applicableServiceNames = const [],
  });

  final String name;
  final MembershipPackageType type;
  final int priceIdr;
  final int? visitQuota;
  final int? durationDays;
  final List<String> applicableServiceNames;
}

final class IssueMembershipInput {
  const IssueMembershipInput({
    required this.packageId,
    required this.branchId,
    this.customerName,
    this.customerPhone,
    this.code,
  });

  final String packageId;
  final String branchId;
  final String? customerName;
  final String? customerPhone;
  final String? code;
}
