import '../../domain/entities/membership.dart';

final class MembershipPackageDto {
  const MembershipPackageDto({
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
  final String type;
  final int priceIdr;
  final int? visitQuota;
  final int? durationDays;
  final List<String> applicableServiceNames;
  final bool isActive;

  factory MembershipPackageDto.fromJson(Map<String, dynamic> json) {
    final price = json['priceCents'] ?? json['priceIdr'] ?? json['price'];
    final names = json['applicableServiceNames'];
    return MembershipPackageDto(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String? ?? 'VISIT_BASED',
      priceIdr: switch (price) {
        int v => v,
        num v => v.toInt(),
        String v => int.tryParse(v) ?? 0,
        _ => 0,
      },
      visitQuota: (json['visitQuota'] as num?)?.toInt(),
      durationDays: (json['durationDays'] as num?)?.toInt(),
      applicableServiceNames: switch (names) {
        List list => list.map((e) => e.toString()).toList(),
        _ => const <String>[],
      },
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  MembershipPackage toEntity() => MembershipPackage(
        id: id,
        name: name,
        type: MembershipPackageTypeApi.fromApi(type),
        priceIdr: priceIdr,
        visitQuota: visitQuota,
        durationDays: durationDays,
        applicableServiceNames: applicableServiceNames,
        isActive: isActive,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'priceCents': priceIdr,
        'visitQuota': visitQuota,
        'durationDays': durationDays,
        'applicableServiceNames': applicableServiceNames,
        'isActive': isActive,
      };
}

final class MembershipRemainingDto {
  const MembershipRemainingDto({
    this.visitsRemaining,
    this.expiresAt,
    this.isExpired = false,
    this.usable = true,
  });

  final int? visitsRemaining;
  final DateTime? expiresAt;
  final bool isExpired;
  final bool usable;

  factory MembershipRemainingDto.fromJson(Map<String, dynamic> json) {
    return MembershipRemainingDto(
      visitsRemaining: (json['visitsRemaining'] as num?)?.toInt(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      isExpired: json['isExpired'] as bool? ?? false,
      usable: json['usable'] as bool? ?? true,
    );
  }

  MembershipRemaining toEntity() => MembershipRemaining(
        visitsRemaining: visitsRemaining,
        expiresAt: expiresAt,
        isExpired: isExpired,
        usable: usable,
      );
}

final class MembershipDto {
  const MembershipDto({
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
  final String? packageType;
  final String code;
  final String? customerName;
  final String? customerPhone;
  final bool isActive;
  final int? visitsRemaining;
  final DateTime? expiresAt;
  final MembershipRemainingDto? remaining;

  factory MembershipDto.fromJson(Map<String, dynamic> json) {
    final pkg = json['package'];
    final remainingRaw = json['remaining'];
    return MembershipDto(
      id: json['id'] as String,
      branchId: json['branchId'] as String,
      packageId: json['packageId'] as String? ??
          (pkg is Map ? pkg['id']?.toString() ?? '' : ''),
      packageName: json['packageName'] as String? ??
          (pkg is Map ? pkg['name']?.toString() : null),
      packageType: json['packageType'] as String? ??
          (pkg is Map ? pkg['type']?.toString() : null),
      code: json['code'] as String,
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      visitsRemaining: (json['visitsRemaining'] as num?)?.toInt(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      remaining: remainingRaw is Map
          ? MembershipRemainingDto.fromJson(
              Map<String, dynamic>.from(remainingRaw),
            )
          : null,
    );
  }

  Membership toEntity() => Membership(
        id: id,
        branchId: branchId,
        packageId: packageId,
        packageName: packageName,
        packageType: packageType == null
            ? null
            : MembershipPackageTypeApi.fromApi(packageType!),
        code: code,
        customerName: customerName,
        customerPhone: customerPhone,
        isActive: isActive,
        visitsRemaining: visitsRemaining,
        expiresAt: expiresAt,
        remaining: remaining?.toEntity(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'branchId': branchId,
        'packageId': packageId,
        'packageName': packageName,
        'packageType': packageType,
        'code': code,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'isActive': isActive,
        'visitsRemaining': visitsRemaining,
        'expiresAt': expiresAt?.toIso8601String(),
      };
}
