import '../../../services/domain/entities/wash_service.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/job_status.dart';

final class JobLineItemDto {
  const JobLineItemDto({
    required this.serviceId,
    required this.name,
    required this.priceIdr,
  });

  final String serviceId;
  final String name;
  final int priceIdr;

  factory JobLineItemDto.fromJson(Map<String, dynamic> json) {
    final price = json['priceCentsSnap'] ??
        json['priceCents'] ??
        json['priceIdr'] ??
        json['price'];
    return JobLineItemDto(
      serviceId: (json['serviceId'] ?? json['id']).toString(),
      name: json['serviceName'] as String? ??
          json['name'] as String? ??
          (json['service'] is Map
              ? (json['service'] as Map)['name']?.toString() ?? ''
              : ''),
      priceIdr: switch (price) {
        int v => v,
        num v => v.toInt(),
        String v => int.tryParse(v) ?? 0,
        _ => 0,
      },
    );
  }

  JobLineItem toEntity() => JobLineItem(
        serviceId: serviceId,
        name: name,
        priceIdr: priceIdr,
      );

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'serviceName': name,
        'priceCentsSnap': priceIdr,
      };
}

final class JobDto {
  const JobDto({
    required this.id,
    required this.branchId,
    required this.plateNumber,
    required this.vehicleType,
    required this.status,
    required this.queuePosition,
    required this.services,
    required this.totalIdr,
    required this.createdAt,
    this.payableIdr,
    this.membershipId,
    this.washerId,
    this.customerName,
    this.customerPhone,
    this.notes,
    this.completedAt,
    this.paymentMethod,
    this.paidAmountIdr,
    this.paidAt,
  });

  final String id;
  final String branchId;
  final String? washerId;
  final String plateNumber;
  final String vehicleType;
  final String status;
  final int queuePosition;
  final List<JobLineItemDto> services;
  final int totalIdr;
  final int? payableIdr;
  final String? membershipId;
  final DateTime createdAt;
  final String? customerName;
  final String? customerPhone;
  final String? notes;
  final DateTime? completedAt;
  final String? paymentMethod;
  final int? paidAmountIdr;
  final DateTime? paidAt;

  factory JobDto.fromJson(Map<String, dynamic> json) {
    final servicesRaw = json['services'] ?? json['jobServices'] ?? const [];
    final payment = json['payment'];
    final total = json['totalCents'] ?? json['totalIdr'] ?? json['total'];
    final payable = json['payableCents'] ?? json['payableIdr'];
    final totalIdr = switch (total) {
      int v => v,
      num v => v.toInt(),
      String v => int.tryParse(v) ?? 0,
      _ => 0,
    };
    return JobDto(
      id: json['id'] as String,
      branchId: json['branchId'] as String,
      washerId: json['washerId'] as String?,
      plateNumber: json['plateNumber'] as String,
      vehicleType: json['vehicleType'] as String? ?? 'CAR',
      status: json['status'] as String? ?? 'WAITING',
      queuePosition: (json['queuePosition'] as num?)?.toInt() ?? 0,
      services: switch (servicesRaw) {
        List list => list
            .whereType<Map>()
            .map((e) => JobLineItemDto.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        _ => const <JobLineItemDto>[],
      },
      totalIdr: totalIdr,
      payableIdr: switch (payable) {
        int v => v,
        num v => v.toInt(),
        String v => int.tryParse(v),
        _ => totalIdr,
      },
      membershipId: json['membershipId'] as String?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      notes: json['notes'] as String?,
      completedAt: DateTime.tryParse(json['completedAt']?.toString() ?? ''),
      paymentMethod: payment is Map ? payment['method']?.toString() : null,
      paidAmountIdr: payment is Map
          ? switch (payment['amountCents'] ?? payment['paidAmount']) {
              int v => v,
              num v => v.toInt(),
              String v => int.tryParse(v),
              _ => null,
            }
          : null,
      paidAt: payment is Map
          ? DateTime.tryParse(payment['paidAt']?.toString() ?? '')
          : null,
    );
  }

  WashJob toEntity() {
    return WashJob(
      id: id,
      branchId: branchId,
      washerId: washerId,
      plateNumber: plateNumber,
      vehicleType: switch (vehicleType.toUpperCase()) {
        'MOTORCYCLE' || 'MOTOR' => VehicleType.motorcycle,
        _ => VehicleType.car,
      },
      customerName: customerName,
      customerPhone: customerPhone,
      notes: notes,
      status: JobStatus.fromApi(status),
      queuePosition: queuePosition,
      services: services.map((e) => e.toEntity()).toList(),
      totalIdr: totalIdr,
      payableIdr: payableIdr ?? totalIdr,
      membershipId: membershipId,
      createdAt: createdAt,
      completedAt: completedAt,
      payment: paidAmountIdr == null
          ? null
          : JobPayment(
              method: paymentMethod ?? 'CASH',
              amountIdr: paidAmountIdr!,
              paidAt: paidAt ?? DateTime.now(),
            ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'branchId': branchId,
        'washerId': washerId,
        'plateNumber': plateNumber,
        'vehicleType': vehicleType,
        'status': status,
        'queuePosition': queuePosition,
        'services': services.map((e) => e.toJson()).toList(),
        'totalCents': totalIdr,
        'payableCents': payableIdr ?? totalIdr,
        'membershipId': membershipId,
        'createdAt': createdAt.toIso8601String(),
        'customerName': customerName,
        'customerPhone': customerPhone,
        'notes': notes,
        'completedAt': completedAt?.toIso8601String(),
        if (paidAmountIdr != null)
          'payment': {
            'method': paymentMethod ?? 'CASH',
            'amountCents': paidAmountIdr,
            'paidAt': (paidAt ?? DateTime.now()).toIso8601String(),
          },
      };
}
