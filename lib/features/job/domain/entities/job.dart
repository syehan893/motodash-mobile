import 'package:equatable/equatable.dart';

import '../../../services/domain/entities/wash_service.dart';
import 'job_status.dart';

final class JobLineItem extends Equatable {
  const JobLineItem({
    required this.serviceId,
    required this.name,
    required this.priceIdr,
  });

  final String serviceId;
  final String name;
  final int priceIdr;

  @override
  List<Object?> get props => [serviceId, name, priceIdr];
}

final class JobPayment extends Equatable {
  const JobPayment({
    required this.method,
    required this.amountIdr,
    required this.paidAt,
  });

  final String method;
  final int amountIdr;
  final DateTime paidAt;

  @override
  List<Object?> get props => [method, amountIdr, paidAt];
}

final class WashJob extends Equatable {
  const WashJob({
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
    this.payment,
  });

  final String id;
  final String branchId;
  final String? washerId;
  final String plateNumber;
  final VehicleType vehicleType;
  final String? customerName;
  final String? customerPhone;
  final String? notes;
  final JobStatus status;
  final int queuePosition;
  final List<JobLineItem> services;
  final int totalIdr;
  /// Amount due after membership coverage (defaults to [totalIdr]).
  final int? payableIdr;
  final String? membershipId;
  final DateTime createdAt;
  final DateTime? completedAt;
  final JobPayment? payment;

  int get computedTotalIdr =>
      services.fold<int>(0, (sum, s) => sum + s.priceIdr);

  int get amountDueIdr => payableIdr ?? totalIdr;

  WashJob copyWith({
    String? id,
    String? branchId,
    String? washerId,
    String? plateNumber,
    VehicleType? vehicleType,
    String? customerName,
    String? customerPhone,
    String? notes,
    JobStatus? status,
    int? queuePosition,
    List<JobLineItem>? services,
    int? totalIdr,
    int? payableIdr,
    String? membershipId,
    DateTime? createdAt,
    DateTime? completedAt,
    JobPayment? payment,
  }) {
    return WashJob(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      washerId: washerId ?? this.washerId,
      plateNumber: plateNumber ?? this.plateNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      queuePosition: queuePosition ?? this.queuePosition,
      services: services ?? this.services,
      totalIdr: totalIdr ?? this.totalIdr,
      payableIdr: payableIdr ?? this.payableIdr,
      membershipId: membershipId ?? this.membershipId,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      payment: payment ?? this.payment,
    );
  }

  @override
  List<Object?> get props => [
        id,
        branchId,
        washerId,
        plateNumber,
        vehicleType,
        customerName,
        customerPhone,
        notes,
        status,
        queuePosition,
        services,
        totalIdr,
        payableIdr,
        membershipId,
        createdAt,
        completedAt,
        payment,
      ];
}

final class CreateJobInput {
  const CreateJobInput({
    required this.branchId,
    required this.plateNumber,
    required this.vehicleType,
    this.customerName,
    this.customerPhone,
    this.notes,
    this.serviceIds = const [],
  });

  final String branchId;
  final String plateNumber;
  final VehicleType vehicleType;
  final String? customerName;
  final String? customerPhone;
  final String? notes;
  final List<String> serviceIds;
}
