import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accounting/presentation/screens/accounting_stub_screen.dart';
import '../../features/analytics/presentation/screens/analytics_stub_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/branch/presentation/providers/branch_providers.dart';
import '../../features/branch/presentation/screens/branch_switcher_screen.dart';
import '../../features/employees/presentation/screens/employees_stub_screen.dart';
import '../../features/home/presentation/screens/home_shell.dart';
import '../../features/job/presentation/screens/create_job_screen.dart';
import '../../features/job/presentation/screens/job_detail_screen.dart';
import '../../features/job/presentation/screens/my_jobs_screen.dart';
import '../../features/membership/presentation/screens/membership_stub_screen.dart';
import '../../features/queue/presentation/screens/queue_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authControllerProvider, (_, __) {
    refresh.value++;
  });
  ref.listen(activeBranchProvider, (_, __) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loggingIn = state.matchedLocation == '/login';
      final selectingBranch = state.matchedLocation == '/branches/select';

      if (auth is AuthUnknown || auth is AuthLoading) {
        return loggingIn ? null : '/login';
      }

      if (auth is AuthUnauthenticated) {
        return loggingIn ? null : '/login';
      }

      if (auth is AuthAuthenticated) {
        final branchState = ref.read(activeBranchProvider);
        if (branchState.isLoading) {
          return loggingIn ? null : (selectingBranch ? null : '/login');
        }

        final branch = branchState.valueOrNull;

        if (branch == null) {
          return selectingBranch ? null : '/branches/select';
        }

        if (loggingIn || selectingBranch) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/branches/select',
        builder: (context, state) =>
            const BranchSwitcherScreen(selectOnly: true),
      ),
      GoRoute(
        path: '/branches',
        builder: (context, state) => const BranchSwitcherScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeShell(),
      ),
      GoRoute(
        path: '/queue',
        builder: (context, state) => const QueueScreen(),
      ),
      GoRoute(
        path: '/jobs',
        builder: (context, state) => const MyJobsScreen(),
      ),
      GoRoute(
        path: '/jobs/new',
        builder: (context, state) => const CreateJobScreen(),
      ),
      GoRoute(
        path: '/jobs/:id',
        builder: (context, state) => JobDetailScreen(
          jobId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/membership',
        builder: (context, state) => const MembershipStubScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsStubScreen(),
      ),
      GoRoute(
        path: '/employees',
        builder: (context, state) => const EmployeesStubScreen(),
      ),
      GoRoute(
        path: '/accounting',
        builder: (context, state) => const AccountingStubScreen(),
      ),
    ],
  );
});
