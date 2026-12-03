import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../branch/presentation/providers/branch_providers.dart';
import 'owner_home_screen.dart';
import 'washer_home_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final branch = ref.watch(selectedBranchProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.coral)),
      );
    }

    final isOwner = user.isOwner;
    final tabs = isOwner ? _ownerTabs : _washerTabs;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Motodash',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.inkMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.name,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                  _RoleChip(role: user.role),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: () async {
                      await ref.read(activeBranchProvider.notifier).clear();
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
                        begin: const Offset(0, 0.02),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey('$_tabIndex-${user.role.name}-${branch?.id}'),
                  child: _tabIndex == 0
                      ? (isOwner
                          ? const OwnerHomeScreen()
                          : const WasherHomeScreen())
                      : _PlaceholderTab(
                          title: tabs[_tabIndex].label,
                          route: tabs[_tabIndex].route,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppShadows.nav,
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppSpacing.bottomNavHeight,
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: tabs[i].icon,
                      label: tabs[i].label,
                      selected: _tabIndex == i,
                      onTap: () {
                        final tab = tabs[i];
                        if (tab.route != null && i != 0) {
                          context.push(tab.route!);
                          return;
                        }
                        setState(() => _tabIndex = i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.inkFaint;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.spring,
            width: selected ? 28 : 24,
            height: selected ? 28 : 24,
            child: Icon(icon, size: selected ? 26 : 22, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title, this.route});

  final String title;
  final String? route;

  @override
  Widget build(BuildContext context) {
    // Non-home tabs push routes; this is a brief fallback.
    return Center(
      child: TextButton(
        onPressed: route == null ? null : () => context.push(route!),
        child: Text('Open $title'),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        role.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.ink,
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
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            boxShadow: AppShadows.soft,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Branch',
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (code != null)
                Text(
                  code!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.expand_more_rounded, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab({
    required this.icon,
    required this.label,
    this.route,
  });

  final IconData icon;
  final String label;
  final String? route;
}

const _washerTabs = <_ShellTab>[
  _ShellTab(icon: Icons.home_outlined, label: 'Home'),
  _ShellTab(icon: Icons.queue_outlined, label: 'Queue', route: '/queue'),
  _ShellTab(icon: Icons.work_outline_rounded, label: 'Jobs', route: '/jobs'),
  _ShellTab(
    icon: Icons.card_membership_outlined,
    label: 'Members',
    route: '/membership',
  ),
];

const _ownerTabs = <_ShellTab>[
  _ShellTab(icon: Icons.home_outlined, label: 'Home'),
  _ShellTab(
    icon: Icons.insights_outlined,
    label: 'Insights',
    route: '/analytics',
  ),
  _ShellTab(icon: Icons.groups_outlined, label: 'Team', route: '/employees'),
  _ShellTab(
    icon: Icons.more_horiz_rounded,
    label: 'More',
    route: '/accounting',
  ),
];
