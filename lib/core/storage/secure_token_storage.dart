import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists JWT access/refresh tokens in platform secure storage.
class SecureTokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'motodash.access_token';
  static const _refreshKey = 'motodash.refresh_token';
  static const _branchKey = 'motodash.active_branch_id';

  final FlutterSecureStorage _storage;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _accessKey, value: accessToken),
      _storage.write(key: _refreshKey, value: refreshToken),
    ]);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
    ]);
  }

  Future<void> saveActiveBranchId(String branchId) =>
      _storage.write(key: _branchKey, value: branchId);

  Future<String?> readActiveBranchId() => _storage.read(key: _branchKey);

  Future<void> clearActiveBranchId() => _storage.delete(key: _branchKey);

  Future<void> clearAll() async {
    await Future.wait([
      clearTokens(),
      clearActiveBranchId(),
    ]);
  }
}
