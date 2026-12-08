import '../models/auth_models.dart';

/// Seed credentials expected to align with Nest seed (when available).
///
/// | Role   | Identifier              | Password    |
/// |--------|-------------------------|-------------|
/// | Owner  | owner@motodash.id      | Password123 |
/// | Washer | washer@motodash.id      | Password123 |
/// | Washer | +6281234567890          | Password123 |
abstract final class AuthMockData {
  static const ownerPassword = 'Password123';
  static const washerPassword = 'Password123';

  static const owner = UserDto(
    id: 'usr_owner_1',
    name: 'Sari Wijaya',
    role: 'OWNER',
    email: 'owner@motodash.id',
    phone: '+628111000001',
    branchIds: ['br_kemang', 'br_bsd', 'br_bekasi'],
  );

  static const washer = UserDto(
    id: 'usr_washer_1',
    name: 'Budi Santoso',
    role: 'WASHER',
    email: 'washer@motodash.id',
    phone: '+6281234567890',
    branchIds: ['br_kemang', 'br_bsd'],
  );

  static AuthSessionDto? tryLogin(String identifier, String password) {
    final key = identifier.trim().toLowerCase();
    final normalizedPhone = identifier.trim().replaceAll(' ', '');

    final isOwner = key == owner.email!.toLowerCase() ||
        normalizedPhone == owner.phone;
    final isWasher = key == washer.email!.toLowerCase() ||
        normalizedPhone == washer.phone;

    if (isOwner && password == ownerPassword) {
      return const AuthSessionDto(
        accessToken: 'mock_access_owner',
        refreshToken: 'mock_refresh_owner',
        user: owner,
      );
    }

    if (isWasher && password == washerPassword) {
      return const AuthSessionDto(
        accessToken: 'mock_access_washer',
        refreshToken: 'mock_refresh_washer',
        user: washer,
      );
    }

    return null;
  }

  static UserDto? userFromToken(String? accessToken) {
    if (accessToken == 'mock_access_owner') return owner;
    if (accessToken == 'mock_access_washer') return washer;
    return null;
  }
}
