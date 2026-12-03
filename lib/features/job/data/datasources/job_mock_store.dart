import '../../../services/data/datasources/service_mock_data.dart';
import '../../../services/domain/entities/wash_service.dart';
import '../../domain/entities/job_status.dart';
import '../models/job_models.dart';

/// In-memory queue/jobs store for UI work when Nest is unreachable.
class JobMockStore {
  JobMockStore._() {
    _seed();
  }

  static final JobMockStore instance = JobMockStore._();

  final List<JobDto> _jobs = [];
  int _seq = 0;

  void _seed() {
    final now = DateTime.now();
    final catalog = ServiceMockData.catalog;
    final carWash = catalog.firstWhere((s) => s.id == 'svc_car_basic');
    final motor = catalog.firstWhere((s) => s.id == 'svc_motor_basic');
    final wax = catalog.firstWhere((s) => s.id == 'svc_car_wax');

    _jobs.addAll([
      _make(
        branchId: 'br_kemang',
        plate: 'B 1234 ABC',
        vehicle: 'CAR',
        status: JobStatus.waiting,
        position: 1,
        services: [carWash],
        createdAt: now.subtract(const Duration(minutes: 18)),
      ),
      _make(
        branchId: 'br_kemang',
        plate: 'B 98 XYZ',
        vehicle: 'MOTORCYCLE',
        status: JobStatus.washing,
        position: 2,
        services: [motor],
        createdAt: now.subtract(const Duration(minutes: 12)),
        customerName: 'Andi',
      ),
      _make(
        branchId: 'br_kemang',
        plate: 'B 7788 KL',
        vehicle: 'CAR',
        status: JobStatus.drying,
        position: 3,
        services: [carWash, wax],
        createdAt: now.subtract(const Duration(minutes: 35)),
        notes: 'Scratch on rear bumper',
      ),
      _make(
        branchId: 'br_kemang',
        plate: 'B 4411 MN',
        vehicle: 'CAR',
        status: JobStatus.ready,
        position: 4,
        services: [carWash],
        createdAt: now.subtract(const Duration(minutes: 50)),
      ),
      _make(
        branchId: 'br_kemang',
        plate: 'B 2200 OP',
        vehicle: 'CAR',
        status: JobStatus.completed,
        position: 0,
        services: [carWash],
        createdAt: now.subtract(const Duration(hours: 2)),
        completedAt: now.subtract(const Duration(hours: 1)),
        paid: 45000,
      ),
    ]);
  }

  JobDto _make({
    required String branchId,
    required String plate,
    required String vehicle,
    required JobStatus status,
    required int position,
    required List services,
    required DateTime createdAt,
    String? customerName,
    String? notes,
    DateTime? completedAt,
    int? paid,
  }) {
    _seq++;
    final lines = services.map((s) {
      final dto = s as dynamic;
      return JobLineItemDto(
        serviceId: dto.id as String,
        name: dto.name as String,
        priceIdr: dto.priceIdr as int,
      );
    }).toList();
    final total = lines.fold<int>(0, (a, b) => a + b.priceIdr);
    return JobDto(
      id: 'job_mock_$_seq',
      branchId: branchId,
      plateNumber: plate,
      vehicleType: vehicle,
      status: status.apiValue,
      queuePosition: position,
      services: lines,
      totalIdr: total,
      createdAt: createdAt,
      customerName: customerName,
      notes: notes,
      completedAt: completedAt,
      paymentMethod: paid == null ? null : 'CASH',
      paidAmountIdr: paid,
      paidAt: completedAt,
      washerId: 'usr_washer_1',
    );
  }

  List<JobDto> queue(String branchId) {
    final active = _jobs
        .where(
          (j) =>
              j.branchId == branchId &&
              JobStatus.fromApi(j.status).isActiveQueue,
        )
        .toList()
      ..sort((a, b) => a.queuePosition.compareTo(b.queuePosition));
    return active;
  }

  JobDto? byId(String id) {
    try {
      return _jobs.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  JobDto create({
    required String branchId,
    required String plateNumber,
    required VehicleType vehicleType,
    String? customerName,
    String? customerPhone,
    String? notes,
    List<String> serviceIds = const [],
  }) {
    final plate = plateNumber.trim().toUpperCase();
    final conflict = queue(branchId).any((j) => j.plateNumber == plate);
    if (conflict) {
      throw StateError('Plate already in active queue');
    }

    final catalog = ServiceMockData.catalog;
    final selected = serviceIds.isEmpty
        ? <JobLineItemDto>[]
        : catalog
            .where((s) => serviceIds.contains(s.id))
            .map(
              (s) => JobLineItemDto(
                serviceId: s.id,
                name: s.name,
                priceIdr: s.priceIdr,
              ),
            )
            .toList();
    final total = selected.fold<int>(0, (a, b) => a + b.priceIdr);
    final position = queue(branchId).length + 1;
    _seq++;
    final job = JobDto(
      id: 'job_mock_$_seq',
      branchId: branchId,
      washerId: 'usr_washer_1',
      plateNumber: plate,
      vehicleType:
          vehicleType == VehicleType.motorcycle ? 'MOTORCYCLE' : 'CAR',
      status: JobStatus.waiting.apiValue,
      queuePosition: position,
      services: selected,
      totalIdr: total,
      createdAt: DateTime.now(),
      customerName: customerName,
      customerPhone: customerPhone,
      notes: notes,
    );
    _jobs.add(job);
    return job;
  }

  JobDto update({
    required String jobId,
    List<String>? serviceIds,
    String? notes,
  }) {
    final idx = _jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) throw StateError('Job not found');
    final current = _jobs[idx];
    var services = current.services;
    var total = current.totalIdr;
    if (serviceIds != null) {
      services = ServiceMockData.catalog
          .where((s) => serviceIds.contains(s.id))
          .map(
            (s) => JobLineItemDto(
              serviceId: s.id,
              name: s.name,
              priceIdr: s.priceIdr,
            ),
          )
          .toList();
      total = services.fold<int>(0, (a, b) => a + b.priceIdr);
    }
    final updated = JobDto(
      id: current.id,
      branchId: current.branchId,
      washerId: current.washerId,
      plateNumber: current.plateNumber,
      vehicleType: current.vehicleType,
      status: current.status,
      queuePosition: current.queuePosition,
      services: services,
      totalIdr: total,
      createdAt: current.createdAt,
      customerName: current.customerName,
      customerPhone: current.customerPhone,
      notes: notes ?? current.notes,
      completedAt: current.completedAt,
      paymentMethod: current.paymentMethod,
      paidAmountIdr: current.paidAmountIdr,
      paidAt: current.paidAt,
    );
    _jobs[idx] = updated;
    return updated;
  }

  JobDto advance(String jobId, JobStatus to) {
    final idx = _jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) throw StateError('Job not found');
    final current = _jobs[idx];
    final from = JobStatus.fromApi(current.status);
    if (!from.canTransitionTo(to) && to != JobStatus.cancelled) {
      throw StateError('Invalid status transition ${from.apiValue} → ${to.apiValue}');
    }
    final updated = JobDto(
      id: current.id,
      branchId: current.branchId,
      washerId: current.washerId,
      plateNumber: current.plateNumber,
      vehicleType: current.vehicleType,
      status: to.apiValue,
      queuePosition: to == JobStatus.cancelled ? 0 : current.queuePosition,
      services: current.services,
      totalIdr: current.totalIdr,
      createdAt: current.createdAt,
      customerName: current.customerName,
      customerPhone: current.customerPhone,
      notes: current.notes,
      completedAt: current.completedAt,
      paymentMethod: current.paymentMethod,
      paidAmountIdr: current.paidAmountIdr,
      paidAt: current.paidAt,
    );
    _jobs[idx] = updated;
    if (to == JobStatus.cancelled) {
      _reindex(current.branchId);
    }
    return updated;
  }

  /// Nest contract: reorder payload is **only** WAITING job ids, every id once.
  List<JobDto> reorder(String branchId, List<String> orderedIds) {
    final active = queue(branchId);
    final waiting = active
        .where((j) => JobStatus.fromApi(j.status) == JobStatus.waiting)
        .toList();
    final inProgress = active
        .where((j) => JobStatus.fromApi(j.status) != JobStatus.waiting)
        .toList();

    final byId = {for (final j in waiting) j.id: j};
    final orderedWaiting = <JobDto>[];
    for (final id in orderedIds) {
      final j = byId.remove(id);
      if (j != null) orderedWaiting.add(j);
    }
    if (byId.isNotEmpty) {
      throw StateError('Reorder must include every waiting job exactly once');
    }

    final merged = [...inProgress, ...orderedWaiting];
    for (var i = 0; i < merged.length; i++) {
      final j = merged[i];
      final idx = _jobs.indexWhere((x) => x.id == j.id);
      _jobs[idx] = JobDto(
        id: j.id,
        branchId: j.branchId,
        washerId: j.washerId,
        plateNumber: j.plateNumber,
        vehicleType: j.vehicleType,
        status: j.status,
        queuePosition: i + 1,
        services: j.services,
        totalIdr: j.totalIdr,
        createdAt: j.createdAt,
        customerName: j.customerName,
        customerPhone: j.customerPhone,
        notes: j.notes,
        completedAt: j.completedAt,
        paymentMethod: j.paymentMethod,
        paidAmountIdr: j.paidAmountIdr,
        paidAt: j.paidAt,
      );
    }
    return queue(branchId);
  }

  JobDto? callNext(String branchId) {
    final waiting = queue(branchId)
        .where((j) => JobStatus.fromApi(j.status) == JobStatus.waiting)
        .toList();
    if (waiting.isEmpty) return null;
    return advance(waiting.first.id, JobStatus.washing);
  }

  JobDto applyMembership({
    required String jobId,
    required String membershipId,
    required int coveredCents,
    required List<String> coveredServiceNames,
  }) {
    final idx = _jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) throw StateError('Job not found');
    final current = _jobs[idx];
    // Prefer matching service lines by name; fallback to coveredCents.
    var covered = 0;
    if (coveredServiceNames.isNotEmpty) {
      for (final line in current.services) {
        final hit = coveredServiceNames.any(
          (n) => n.toLowerCase() == line.name.toLowerCase(),
        );
        if (hit) covered += line.priceIdr;
      }
    }
    if (covered == 0) covered = coveredCents;
    final payable = (current.totalIdr - covered).clamp(0, current.totalIdr);
    final updated = JobDto(
      id: current.id,
      branchId: current.branchId,
      washerId: current.washerId,
      plateNumber: current.plateNumber,
      vehicleType: current.vehicleType,
      status: current.status,
      queuePosition: current.queuePosition,
      services: current.services,
      totalIdr: current.totalIdr,
      payableIdr: payable,
      membershipId: membershipId,
      createdAt: current.createdAt,
      customerName: current.customerName,
      customerPhone: current.customerPhone,
      notes: current.notes,
      completedAt: current.completedAt,
      paymentMethod: current.paymentMethod,
      paidAmountIdr: current.paidAmountIdr,
      paidAt: current.paidAt,
    );
    _jobs[idx] = updated;
    return updated;
  }

  JobDto completeCash(String jobId, int paidAmountIdr) {
    final idx = _jobs.indexWhere((j) => j.id == jobId);
    if (idx < 0) throw StateError('Job not found');
    final current = _jobs[idx];
    final from = JobStatus.fromApi(current.status);
    if (from != JobStatus.ready) {
      throw StateError('Job must be Ready before cash complete');
    }
    final now = DateTime.now();
    final updated = JobDto(
      id: current.id,
      branchId: current.branchId,
      washerId: current.washerId,
      plateNumber: current.plateNumber,
      vehicleType: current.vehicleType,
      status: JobStatus.completed.apiValue,
      queuePosition: 0,
      services: current.services,
      totalIdr: current.totalIdr,
      createdAt: current.createdAt,
      customerName: current.customerName,
      customerPhone: current.customerPhone,
      notes: current.notes,
      completedAt: now,
      paymentMethod: 'CASH',
      paidAmountIdr: paidAmountIdr,
      paidAt: now,
    );
    _jobs[idx] = updated;
    _reindex(current.branchId);
    return updated;
  }

  List<JobDto> mineToday(String branchId, {JobStatus? status}) {
    final start = DateTime.now();
    final dayStart = DateTime(start.year, start.month, start.day);
    return _jobs.where((j) {
      if (j.branchId != branchId) return false;
      if (j.createdAt.isBefore(dayStart)) return false;
      if (status != null && JobStatus.fromApi(j.status) != status) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void _reindex(String branchId) {
    final q = queue(branchId);
    for (var i = 0; i < q.length; i++) {
      final j = q[i];
      final idx = _jobs.indexWhere((x) => x.id == j.id);
      _jobs[idx] = JobDto(
        id: j.id,
        branchId: j.branchId,
        washerId: j.washerId,
        plateNumber: j.plateNumber,
        vehicleType: j.vehicleType,
        status: j.status,
        queuePosition: i + 1,
        services: j.services,
        totalIdr: j.totalIdr,
        createdAt: j.createdAt,
        customerName: j.customerName,
        customerPhone: j.customerPhone,
        notes: j.notes,
        completedAt: j.completedAt,
        paymentMethod: j.paymentMethod,
        paidAmountIdr: j.paidAmountIdr,
        paidAt: j.paidAt,
      );
    }
  }
}
