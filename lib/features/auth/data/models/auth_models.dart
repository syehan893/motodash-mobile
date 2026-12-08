import '../../domain/entities/user.dart';
import '../../domain/entities/user_role.dart';

final class UserDto {
  const UserDto({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.phone,
    this.branchIds = const [],
  });

  final String id;
  final String name;
  final String role;
  final String? email;
  final String? phone;
  final List<String> branchIds;

  factory UserDto.fromJson(Map<String, dynamic> json) {
    final branches = json['branchIds'] ?? json['branches'];
    return UserDto(
      id: json['id'] as String,
      name: json['name'] as String? ?? json['fullName'] as String? ?? '',
      role: json['role'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      branchIds: switch (branches) {
        List list => list
            .map((e) => e is Map ? e['id'].toString() : e.toString())
            .toList(),
        _ => const <String>[],
      },
    );
  }

  User toEntity() {
    return User(
      id: id,
      name: name,
      role: UserRole.fromApi(role),
      email: email,
      phone: phone,
      branchIds: branchIds,
    );
  }
}

final class AuthSessionDto {
  const AuthSessionDto({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserDto user;

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>? ?? json;
    return AuthSessionDto(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      user: UserDto.fromJson(userJson),
    );
  }

  AuthSession toEntity() {
    return AuthSession(
      user: user.toEntity(),
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}
