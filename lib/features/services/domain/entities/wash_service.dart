import 'package:equatable/equatable.dart';

enum VehicleType { car, motorcycle }

final class WashService extends Equatable {
  const WashService({
    required this.id,
    required this.name,
    required this.priceIdr,
    required this.vehicleType,
    this.description,
    this.isActive = true,
  });

  final String id;
  final String name;
  final int priceIdr;
  final VehicleType vehicleType;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props =>
      [id, name, priceIdr, vehicleType, description, isActive];
}
