import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:motodash/views/screens/auth/login_screen.dart';
import 'package:motodash/views/screens/splash/splash_screen.dart';

final GoRouter router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const SplashScreen();
      },
      routes: <RouteBase>[
        GoRoute(
          path: 'login',
          builder: (BuildContext context, GoRouterState state) {
            return const LoginSreen();
          },
        ),
      ],
    ),
  ],
);
