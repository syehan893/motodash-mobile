import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../branch/presentation/providers/branch_providers.dart';
import 'owner_home_screen.dart';
import 'washer_home_screen.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final branch = ref.watch(selectedBranchProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.softCanvas),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MOTODASH',
                            style: theme.textTheme.labelLarge?.copyWith(
                              letterSpacing: 1.6,
                              color: AppColors.tealDeep,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.name,
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    _RoleChip(role: user.role),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      tooltip: 'Sign out',
                      onPressed: () async {
                        await ref
                            .read(activeBranchProvider.notifier)
                            .clear();
                        await ref.read(authControllerProvider.notifier).logout();
                      },
                      icon: const Icon(Icons.logout_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _BranchSwitcherBar(
                  label: branch?.name ?? 'Select branch',
                  code: branch?.code,
                  onTap: () => context.push('/branches'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.normal,
                  switchInCurve: AppMotion.easeOut,
                  switchOutCurve: AppMotion.easeInOut,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.03),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey('${user.role.name}-${branch?.id}'),
                    child: user.isOwner
                        ? const OwnerHomeScreen()
                        : const WasherHomeScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final color =
        role == UserRole.owner ? AppColors.ownerAccent : AppColors.washerAccent;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        role.label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _BranchSwitcherBar extends StatelessWidget {
  const _BranchSwitcherBar({
    required this.label,
    required this.onTap,
    this.code,
  });

  final String label;
  final String? code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.storefront_outlined, color: AppColors.tealDeep),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Branch', style: theme.textTheme.labelSmall),
                    Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (code != null)
                Text(
                  code!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.tealDeep,
                  ),
                ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.swap_horiz_rounded, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
