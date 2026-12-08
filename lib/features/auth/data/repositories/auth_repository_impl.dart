import '../../../../core/config/env.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_mock_data.dart';
import '../datasources/auth_remote_datasource.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required SecureTokenStorage tokenStorage,
  })  : _remote = remote,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remote;
  final SecureTokenStorage _tokenStorage;

  @override
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final dto = await _remote.login(
        identifier: identifier,
        password: password,
      );
      final session = dto.toEntity();
      await _tokenStorage.saveTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      return Success(session);
    } on UnauthorizedException catch (e) {
      return Err(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<User>> me() async {
    try {
      final dto = await _remote.me();
      return Success(dto.toEntity());
    } on UnauthorizedException catch (e) {
      return Err(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Always clear local session.
    }
    await _tokenStorage.clearAll();
    return const Success(null);
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    try {
      final access = await _tokenStorage.readAccessToken();
      final refresh = await _tokenStorage.readRefreshToken();
      if (access == null || access.isEmpty) {
        return const Success(null);
      }

      // Mock tokens: restore without network.
      final mockUser = AuthMockData.userFromToken(access);
      if (mockUser != null) {
        return Success(
          AuthSession(
            user: mockUser.toEntity(),
            accessToken: access,
            refreshToken: refresh ?? '',
          ),
        );
      }

      if (Env.forceMockApi) {
        await _tokenStorage.clearTokens();
        return const Success(null);
      }

      final meResult = await me();
      switch (meResult) {
        case Success(:final value):
          return Success(
            AuthSession(
              user: value,
              accessToken: access,
              refreshToken: refresh ?? '',
            ),
          );
        case Err(:final failure):
          if (failure is AuthFailure) {
            await _tokenStorage.clearTokens();
            return const Success(null);
          }
          return Err(failure);
      }
    } catch (e) {
      return Err(UnexpectedFailure(e.toString()));
    }
  }
}
