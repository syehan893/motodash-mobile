import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:motodash/core/netwwork/network.dart';
import 'package:motodash/data/datasources/datasource.dart';
import 'package:motodash/data/models/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@injectable
class AuthRepository {
  final SupabaseAuthDatasource _datasource;
  final SessionManager _sessionManager;
  final UserLocalDatasource _userLocalDatasource;
  final AuthService _authService;

  AuthRepository({required SupabaseAuthDatasource datasource, required SessionManager sessionManager, required UserLocalDatasource userLocalDatasource, required AuthService authService}) : _datasource = datasource, _sessionManager = sessionManager, _userLocalDatasource = userLocalDatasource, _authService = authService;



  Future<UserModel?> signUp(String email, String password) async {
    final response = await _datasource.signUp(email, password);
    if (response.user != null && response.session != null) {
      await _sessionManager.saveSession(response.session!);
      return UserModel.fromSupabaseUser(response.user!);
    }
    return null;
  }

  Future<UserModel?> signIn(String email, String password) async {
    final response = await _datasource.signIn(email, password);
    if (response.user != null && response.session != null) {
      UserModel user = UserModel.fromSupabaseUser(response.user!);
      await _sessionManager.saveSession(response.session!);
      await _userLocalDatasource.saveUser(user.email);
      return user;
    }
    return null;
  }
   Future<void> signOut() async {
    await _datasource.signOut();
    await _userLocalDatasource.clearUser();
    await _sessionManager.clearSession();
  }

  Future<String?> getAccessToken() async {
    return await _authService.getAccessToken();
  }
}
