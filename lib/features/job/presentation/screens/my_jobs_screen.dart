import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/md_list_row.dart';
import '../../domain/entities/job_status.dart';
import '../providers/job_providers.dart';
import '../widgets/job_status_chip.dart';

class MyJobsScreen extends ConsumerWidget {
  const MyJobsScreen({super.key});

  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final _time = DateFormat.Hm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filter = ref.watch(myJobsFilterProvider);
    final jobsAsync = ref.watch(myJobsTodayProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('My jobs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: FadeSlideIn(
              child: Text(
                'Today at this branch',
                style: theme.textTheme.headlineSmall,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: filter == null,
                  onTap: () =>
                      ref.read(myJobsFilterProvider.notifier).state = null,
                ),
                for (final status in [
                  ...JobStatus.activePipeline,
                  JobStatus.completed,
                  JobStatus.cancelled,
                ])
                  _FilterChip(
                    label: status.label,
                    selected: filter == status,
                    onTap: () => ref
                        .read(myJobsFilterProvider.notifier)
                        .state = status,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: jobsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.coral),
              ),
              error: (e, _) => Center(
                child: Text(
                  '$e',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.danger),
                ),
              ),
              data: (jobs) {
                if (jobs.isEmpty) {
                  return Center(
                    child: Text(
                      'No jobs match this filter.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.coral,
                  onRefresh: () async {
                    ref.invalidate(myJobsTodayProvider);
                    await ref.read(myJobsTodayProvider.future);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    itemCount: jobs.length,
                    itemBuilder: (context, index) {
                      final job = jobs[index];
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 30 * index),
                        child: Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: MdListRow(
                            title: job.plateNumber,
                            subtitle:
                                '${_time.format(job.createdAt)} · ${_currency.format(job.totalIdr)}',
                            trailing: JobStatusChip(status: job.status),
                            onTap: () => context.push('/jobs/${job.id}'),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.ink,
        labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? Colors.white : AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: selected ? AppColors.ink : AppColors.border,
        ),
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
      ),
    );
  }
}
