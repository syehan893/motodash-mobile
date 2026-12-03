import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/demo_bootstrap.dart';
import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/auth_mock_data.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final storage = ref.watch(secureTokenStorageProvider);
  return AuthRepositoryImpl(
    remote: AuthRemoteDataSourceImpl(
      dio,
      useMockOnly: Env.forceMockApi,
      allowMockFallback: Env.mockFallback,
    ),
    tokenStorage: storage,
  );
});

sealed class AuthState {
  const AuthState();
}

final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);
  final AuthSession session;

  User get user => session.user;
  UserRole get role => session.user.role;
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.message});
  final String? message;
}

final class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthUnknown()) {
    restore();
  }

  final AuthRepository _repository;

  Future<void> restore() async {
    state = const AuthLoading();

    if (isDemoAuthenticated) {
      final identifier =
          isDemoWasher ? 'washer@motodash.id' : 'owner@motodash.id';
      final dto = AuthMockData.tryLogin(identifier, 'Password123');
      if (dto != null) {
        final session = dto.toEntity();
        state = AuthAuthenticated(session);
        return;
      }
    }

    final result = await _repository.restoreSession();
    state = result.fold(
      onSuccess: (session) =>
          session == null
              ? const AuthUnauthenticated()
              : AuthAuthenticated(session),
      onFailure: (failure) => AuthUnauthenticated(message: failure.message),
    );
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    state = const AuthLoading();
    final result = await _repository.login(
      identifier: identifier,
      password: password,
    );
    return result.fold(
      onSuccess: (session) {
        state = AuthAuthenticated(session);
        return true;
      },
      onFailure: (failure) {
        state = AuthUnauthenticated(message: failure.message);
        return false;
      },
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthUnauthenticated();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

final currentUserProvider = Provider<User?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return switch (auth) {
    AuthAuthenticated(:final session) => session.user,
    _ => null,
  };
});
