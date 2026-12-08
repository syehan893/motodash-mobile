import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/md_list_row.dart';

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
        AppSpacing.xxl,
      ),
      children: [
        FadeSlideIn(
          child: Text(
            'Today at your branches',
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        FadeSlideIn(
          delay: const Duration(milliseconds: 40),
          child: Text(
            'Live metrics arrive with Nest APIs. Navigation is ready.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.inkMuted,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          delay: const Duration(milliseconds: 80),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overview',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Revenue, jobs, and active queue will show here once the API is online.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.coral,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => context.push('/analytics'),
                    child: const Text('View insights'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FadeSlideIn(
          delay: const Duration(milliseconds: 110),
          child: Text(
            'Manage',
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final entry in _ownerLinks.asMap().entries)
          FadeSlideIn(
            delay: Duration(milliseconds: 120 + entry.key * 35),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: MdListRow(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(entry.value.icon, color: AppColors.ink),
                ),
                title: entry.value.label,
                subtitle: entry.value.subtitle,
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
