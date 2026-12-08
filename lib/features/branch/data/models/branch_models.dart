import '../../domain/entities/branch.dart';

final class BranchDto {
  const BranchDto({
    required this.id,
    required this.name,
    required this.code,
    this.address,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String code;
  final String? address;
  final bool isActive;

  factory BranchDto.fromJson(Map<String, dynamic> json) {
    return BranchDto(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String? ?? json['slug'] as String? ?? '',
      address: json['address'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Branch toEntity() {
    return Branch(
      id: id,
      name: name,
      code: code,
      address: address,
      isActive: isActive,
    );
  }
}
