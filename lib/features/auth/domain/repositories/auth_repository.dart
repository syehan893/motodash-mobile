import '../../../../core/result/result.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  });

  Future<Result<User>> me();

  Future<Result<void>> logout();

  Future<Result<AuthSession?>> restoreSession();
}
