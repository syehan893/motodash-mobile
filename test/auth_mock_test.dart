import 'package:flutter_test/flutter_test.dart';
import 'package:motodash/features/auth/data/datasources/auth_mock_data.dart';
import 'package:motodash/features/auth/domain/entities/user_role.dart';

void main() {
  group('AuthMockData', () {
    test('logs in owner with email', () {
      final session = AuthMockData.tryLogin('owner@motodash.id', 'Password123');
      expect(session, isNotNull);
      expect(session!.user.role, 'OWNER');
      expect(session.user.toEntity().role, UserRole.owner);
    });

    test('logs in washer with phone', () {
      final session =
          AuthMockData.tryLogin('+6281234567890', 'Password123');
      expect(session, isNotNull);
      expect(session!.user.toEntity().role, UserRole.washer);
    });

    test('rejects bad password', () {
      expect(
        AuthMockData.tryLogin('owner@motodash.id', 'wrong'),
        isNull,
      );
    });
  });
}
