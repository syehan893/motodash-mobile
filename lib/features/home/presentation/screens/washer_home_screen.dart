import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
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
        AppSpacing.xl,
      ),
      children: [
        FadeSlideIn(
          child: Text('Washer workspace', style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.xs),
        FadeSlideIn(
          delay: const Duration(milliseconds: 50),
          child: Text(
            'Queue and job capture arrive in the next wave. Use the hooks below.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const FadeSlideIn(
          delay: Duration(milliseconds: 100),
          child: _ActionGrid(
            items: [
              _ActionItem(
                icon: Icons.queue_outlined,
                label: 'Queue',
                route: '/queue',
              ),
              _ActionItem(
                icon: Icons.add_circle_outline,
                label: 'New job',
                route: '/jobs/new',
              ),
              _ActionItem(
                icon: Icons.history_rounded,
                label: 'My jobs',
                route: '/jobs',
              ),
              _ActionItem(
                icon: Icons.card_membership_outlined,
                label: 'Membership',
                route: '/membership',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FadeSlideIn(
          delay: const Duration(milliseconds: 160),
          child: Text('Branch services', style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.sm),
        servicesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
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
                    delay: Duration(milliseconds: 180 + i * 40),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    services[i].name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  Text(
                                    services[i].vehicleType.name.toUpperCase(),
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              currency.format(services[i].priceIdr),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.tealDeep,
                              ),
                            ),
                          ],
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

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.items});

  final List<_ActionItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: 1.45,
      children: items
          .map(
            (item) => Material(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: InkWell(
                onTap: () => context.push(item.route),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(item.icon, color: AppColors.tealDeep),
                      Text(
                        item.label,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.ink,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ActionItem {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;
}
