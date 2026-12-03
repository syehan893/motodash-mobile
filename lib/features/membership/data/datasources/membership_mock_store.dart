import '../../domain/entities/membership.dart';
import '../models/membership_models.dart';

class MembershipMockStore {
  MembershipMockStore._() {
    _seed();
  }

  static final MembershipMockStore instance = MembershipMockStore._();

  final List<MembershipPackageDto> _packages = [];
  final List<MembershipDto> _memberships = [];
  int _seq = 0;

  void _seed() {
    _packages.addAll([
      const MembershipPackageDto(
        id: 'pkg_visit_car',
        name: '5-Wash Car Package',
        type: 'VISIT_BASED',
        priceIdr: 150000,
        visitQuota: 5,
        applicableServiceNames: ['Basic Car Wash'],
      ),
      const MembershipPackageDto(
        id: 'pkg_month_motor',
        name: 'Monthly Unlimited Motorcycle',
        type: 'DURATION_UNLIMITED',
        priceIdr: 200000,
        durationDays: 30,
        applicableServiceNames: ['Motorcycle Wash'],
      ),
    ]);

    _memberships.addAll([
      MembershipDto(
        id: 'mem_visit_1',
        branchId: 'br_kemang',
        packageId: 'pkg_visit_car',
        packageName: '5-Wash Car Package',
        packageType: 'VISIT_BASED',
        code: 'MD-VISIT01',
        customerName: 'Rina',
        customerPhone: '+628121000111',
        isActive: true,
        visitsRemaining: 5,
        remaining: const MembershipRemainingDto(
          visitsRemaining: 5,
          usable: true,
        ),
      ),
      MembershipDto(
        id: 'mem_month_1',
        branchId: 'br_kemang',
        packageId: 'pkg_month_motor',
        packageName: 'Monthly Unlimited Motorcycle',
        packageType: 'DURATION_UNLIMITED',
        code: 'MD-MONTH01',
        customerName: 'Dewi',
        customerPhone: '+628121000222',
        isActive: true,
        expiresAt: DateTime.now().add(const Duration(days: 22)),
        remaining: MembershipRemainingDto(
          expiresAt: DateTime.now().add(const Duration(days: 22)),
          usable: true,
        ),
      ),
    ]);
  }

  List<MembershipPackageDto> packages({bool activeOnly = false}) {
    if (!activeOnly) return List.unmodifiable(_packages);
    return _packages.where((p) => p.isActive).toList();
  }

  MembershipPackageDto createPackage({
    required String name,
    required MembershipPackageType type,
    required int priceIdr,
    int? visitQuota,
    int? durationDays,
    List<String> applicableServiceNames = const [],
  }) {
    _seq++;
    final dto = MembershipPackageDto(
      id: 'pkg_mock_$_seq',
      name: name,
      type: type.apiValue,
      priceIdr: priceIdr,
      visitQuota: visitQuota,
      durationDays: durationDays,
      applicableServiceNames: applicableServiceNames,
    );
    _packages.add(dto);
    return dto;
  }

  MembershipPackageDto updatePackage({
    required String id,
    String? name,
    int? priceIdr,
    int? visitQuota,
    int? durationDays,
    List<String>? applicableServiceNames,
    bool? isActive,
  }) {
    final idx = _packages.indexWhere((p) => p.id == id);
    if (idx < 0) throw StateError('Package not found');
    final cur = _packages[idx];
    final updated = MembershipPackageDto(
      id: cur.id,
      name: name ?? cur.name,
      type: cur.type,
      priceIdr: priceIdr ?? cur.priceIdr,
      visitQuota: visitQuota ?? cur.visitQuota,
      durationDays: durationDays ?? cur.durationDays,
      applicableServiceNames:
          applicableServiceNames ?? cur.applicableServiceNames,
      isActive: isActive ?? cur.isActive,
    );
    _packages[idx] = updated;
    return updated;
  }

  void deactivatePackage(String id) {
    updatePackage(id: id, isActive: false);
  }

  List<MembershipDto> branchMemberships(String branchId) {
    return _memberships
        .where((m) => m.branchId == branchId && m.isActive)
        .toList();
  }

  MembershipDto issue({
    required String packageId,
    required String branchId,
    String? customerName,
    String? customerPhone,
    String? code,
  }) {
    final pkg = _packages.firstWhere(
      (p) => p.id == packageId,
      orElse: () => throw StateError('Package not found'),
    );
    _seq++;
    final dto = MembershipDto(
      id: 'mem_mock_$_seq',
      branchId: branchId,
      packageId: pkg.id,
      packageName: pkg.name,
      packageType: pkg.type,
      code: (code == null || code.isEmpty)
          ? 'MD-MOCK$_seq'
          : code.toUpperCase(),
      customerName: customerName,
      customerPhone: customerPhone,
      isActive: true,
      visitsRemaining: pkg.visitQuota,
      expiresAt: pkg.durationDays == null
          ? null
          : DateTime.now().add(Duration(days: pkg.durationDays!)),
      remaining: MembershipRemainingDto(
        visitsRemaining: pkg.visitQuota,
        expiresAt: pkg.durationDays == null
            ? null
            : DateTime.now().add(Duration(days: pkg.durationDays!)),
        usable: true,
      ),
    );
    _memberships.add(dto);
    return dto;
  }

  MembershipDto updateMembership({
    required String id,
    String? customerName,
    String? customerPhone,
    int? visitsRemaining,
    DateTime? expiresAt,
    bool? isActive,
  }) {
    final idx = _memberships.indexWhere((m) => m.id == id);
    if (idx < 0) throw StateError('Membership not found');
    final cur = _memberships[idx];
    final updated = MembershipDto(
      id: cur.id,
      branchId: cur.branchId,
      packageId: cur.packageId,
      packageName: cur.packageName,
      packageType: cur.packageType,
      code: cur.code,
      customerName: customerName ?? cur.customerName,
      customerPhone: customerPhone ?? cur.customerPhone,
      isActive: isActive ?? cur.isActive,
      visitsRemaining: visitsRemaining ?? cur.visitsRemaining,
      expiresAt: expiresAt ?? cur.expiresAt,
      remaining: MembershipRemainingDto(
        visitsRemaining: visitsRemaining ?? cur.visitsRemaining,
        expiresAt: expiresAt ?? cur.expiresAt,
        usable: (isActive ?? cur.isActive),
      ),
    );
    _memberships[idx] = updated;
    return updated;
  }

  void cancel(String id) {
    updateMembership(id: id, isActive: false);
  }

  List<({MembershipDto membership, MembershipRemainingDto remaining})> lookup({
    required String branchId,
    String? code,
    String? phone,
  }) {
    final needleCode = code?.trim().toUpperCase();
    final needlePhone = phone?.trim();
    return _memberships
        .where((m) {
          if (m.branchId != branchId || !m.isActive) return false;
          if (needleCode != null && needleCode.isNotEmpty) {
            return m.code.toUpperCase() == needleCode;
          }
          if (needlePhone != null && needlePhone.isNotEmpty) {
            return (m.customerPhone ?? '') == needlePhone;
          }
          return false;
        })
        .map(
          (m) => (
            membership: m,
            remaining: m.remaining ??
                MembershipRemainingDto(
                  visitsRemaining: m.visitsRemaining,
                  expiresAt: m.expiresAt,
                  usable: m.isActive,
                ),
          ),
        )
        .toList();
  }
}
