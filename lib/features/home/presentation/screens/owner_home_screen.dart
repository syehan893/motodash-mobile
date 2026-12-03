import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';

class OwnerHomeScreen extends StatelessWidget {
  const OwnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        FadeSlideIn(
          child: Text('Owner dashboard', style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.xs),
        FadeSlideIn(
          delay: const Duration(milliseconds: 50),
          child: Text(
            'Analytics, employees, and exports ship in later waves. Navigation hooks are ready.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          delay: const Duration(milliseconds: 90),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: AppColors.heroWash,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today at a glance',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Live revenue, jobs, and queue metrics will appear here once the Nest APIs are online.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final entry in _ownerLinks.asMap().entries)
          FadeSlideIn(
            delay: Duration(milliseconds: 120 + entry.key * 40),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  side: const BorderSide(color: AppColors.border),
                ),
                tileColor: AppColors.surfaceRaised,
                leading: Icon(entry.value.icon, color: AppColors.ownerAccent),
                title: Text(entry.value.label),
                subtitle: Text(entry.value.subtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(entry.value.route),
              ),
            ),
          ),
      ],
    );
  }
}

class _OwnerLink {
  const _OwnerLink({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final String route;
}

const _ownerLinks = <_OwnerLink>[
  _OwnerLink(
    icon: Icons.insights_outlined,
    label: 'Analytics',
    subtitle: 'Revenue by branch, washer, service',
    route: '/analytics',
  ),
  _OwnerLink(
    icon: Icons.groups_outlined,
    label: 'Employees',
    subtitle: 'Manage washers and assignments',
    route: '/employees',
  ),
  _OwnerLink(
    icon: Icons.card_membership_outlined,
    label: 'Membership',
    subtitle: 'Packages and active members',
    route: '/membership',
  ),
  _OwnerLink(
    icon: Icons.file_download_outlined,
    label: 'Accounting export',
    subtitle: 'CSV revenue export',
    route: '/accounting',
  ),
  _OwnerLink(
    icon: Icons.queue_outlined,
    label: 'Live queue',
    subtitle: 'Branch queue overview',
    route: '/queue',
  ),
];
