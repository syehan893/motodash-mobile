import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/md_card.dart';
import '../../../../shared/widgets/md_list_row.dart';
import '../../../services/presentation/providers/service_providers.dart';

class WasherHomeScreen extends ConsumerWidget {
  const WasherHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final servicesAsync = ref.watch(branchServicesProvider);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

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
            'Ready for the next vehicle',
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        FadeSlideIn(
          delay: const Duration(milliseconds: 40),
          child: Text(
            'Queue capture lands next. Start with the shortcuts below.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.inkMuted,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(
          delay: const Duration(milliseconds: 80),
          child: Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.add_rounded,
                  label: 'New job',
                  emphasized: true,
                  onTap: () => context.push('/jobs/new'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickAction(
                  icon: Icons.queue_outlined,
                  label: 'Queue',
                  onTap: () => context.push('/queue'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FadeSlideIn(
          delay: const Duration(milliseconds: 110),
          child: Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.history_rounded,
                  label: 'My jobs',
                  onTap: () => context.push('/jobs'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickAction(
                  icon: Icons.card_membership_outlined,
                  label: 'Membership',
                  onTap: () => context.push('/membership'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FadeSlideIn(
          delay: const Duration(milliseconds: 140),
          child: Text(
            'Branch services',
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        servicesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.coral),
            ),
          ),
          error: (e, _) => Text(
            e.toString(),
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
          data: (services) {
            if (services.isEmpty) {
              return Text(
                'No services configured for this branch.',
                style: theme.textTheme.bodyMedium,
              );
            }
            return Column(
              children: [
                for (var i = 0; i < services.length; i++)
                  FadeSlideIn(
                    delay: Duration(milliseconds: 160 + i * 30),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: MdListRow(
                        title: services[i].name,
                        subtitle: services[i].vehicleType.name.toUpperCase(),
                        trailing: Text(
                          currency.format(services[i].priceIdr),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (emphasized) {
      return Material(
        color: AppColors.coral,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MdCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.ink),
          const SizedBox(height: AppSpacing.lg),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
