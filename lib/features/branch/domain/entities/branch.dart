import 'package:equatable/equatable.dart';

final class Branch extends Equatable {
  const Branch({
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

  @override
  List<Object?> get props => [id, name, code, address, isActive];
}
