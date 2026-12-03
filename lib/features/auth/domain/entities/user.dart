import 'package:equatable/equatable.dart';

import 'user_role.dart';

final class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.phone,
    this.branchIds = const [],
  });

  final String id;
  final String name;
  final UserRole role;
  final String? email;
  final String? phone;
  final List<String> branchIds;

  bool get isOwner => role == UserRole.owner;
  bool get isWasher => role == UserRole.washer;

  String get identifierLabel {
    if (email != null && email!.isNotEmpty) return email!;
    if (phone != null && phone!.isNotEmpty) return phone!;
    return id;
  }

  User copyWith({
    String? id,
    String? name,
    UserRole? role,
    String? email,
    String? phone,
    List<String>? branchIds,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      branchIds: branchIds ?? this.branchIds,
    );
  }

  @override
  List<Object?> get props => [id, name, role, email, phone, branchIds];
}

final class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final User user;
  final String accessToken;
  final String refreshToken;

  @override
  List<Object?> get props => [user, accessToken, refreshToken];
}
