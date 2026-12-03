import '../../domain/entities/wash_service.dart';

final class WashServiceDto {
  const WashServiceDto({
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
  final String vehicleType;
  final String? description;
  final bool isActive;

  factory WashServiceDto.fromJson(Map<String, dynamic> json) {
    final price = json['priceIdr'] ?? json['price'] ?? json['basePrice'];
    return WashServiceDto(
      id: json['id'] as String,
      name: json['name'] as String,
      priceIdr: switch (price) {
        int v => v,
        num v => v.toInt(),
        String v => int.tryParse(v) ?? 0,
        _ => 0,
      },
      vehicleType: json['vehicleType'] as String? ?? 'CAR',
      description: json['description'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  WashService toEntity() {
    return WashService(
      id: id,
      name: name,
      priceIdr: priceIdr,
      vehicleType: switch (vehicleType.toUpperCase()) {
        'MOTORCYCLE' || 'MOTOR' => VehicleType.motorcycle,
        _ => VehicleType.car,
      },
      description: description,
      isActive: isActive,
    );
  }
}
