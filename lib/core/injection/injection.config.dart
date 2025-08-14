// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:motodash/views/cubits/login_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

import '../../data/datasources/datasource.dart' as _i453;
import '../../data/datasources/local/session_manager_datasource.dart' as _i207;
import '../../data/datasources/local/user_local_datasource.dart' as _i533;
import '../../data/datasources/remote/supbase__auth_datasource.dart' as _i642;
import '../../data/repositories/auth_repository.dart' as _i481;
import '../netwwork/auth_interceptor.dart' as _i151;
import '../netwwork/network.dart' as _i585;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> $init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    gh.factory<_i207.SessionManager>(() => _i207.SessionManager());
    gh.singleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.singleton<_i533.UserLocalDatasource>(() => _i533.UserLocalDatasource());
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.singleton<_i151.AuthService>(() => _i151.AuthService(
          gh<_i454.SupabaseClient>(),
          gh<_i207.SessionManager>(),
        ));
    gh.factory<_i642.SupabaseAuthDatasource>(
        () => _i642.SupabaseAuthDatasource(gh<_i454.SupabaseClient>()));
    gh.factory<_i481.AuthRepository>(() => _i481.AuthRepository(
          datasource: gh<_i453.SupabaseAuthDatasource>(),
          sessionManager: gh<_i453.SessionManager>(),
          userLocalDatasource: gh<_i453.UserLocalDatasource>(),
          authService: gh<_i585.AuthService>(),
        ));
    gh.factory<AuthCubit>(() => AuthCubit(gh<_i481.AuthRepository>()));
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
