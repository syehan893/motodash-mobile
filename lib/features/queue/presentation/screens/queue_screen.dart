import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../job/domain/entities/job.dart';
import '../../../job/domain/entities/job_status.dart';
import '../../../job/presentation/providers/job_providers.dart';
import '../../../job/presentation/widgets/job_queue_tile.dart';

class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {
  bool _calling = false;

  Future<void> _callNext() async {
    setState(() => _calling = true);
    final err = await ref.read(queueProvider.notifier).callNext();
    if (!mounted) return;
    setState(() => _calling = false);
    final messenger = ScaffoldMessenger.of(context);
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Next vehicle called — now washing')),
      );
    }
  }

  Future<void> _onReorderWaiting(
    List<WashJob> waiting,
    int oldIndex,
    int newIndex,
  ) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final ordered = List<WashJob>.from(waiting);
    final item = ordered.removeAt(oldIndex);
    ordered.insert(newIndex, item);

    final current = ref.read(queueProvider).valueOrNull ?? const <WashJob>[];
    final inProgress =
        current.where((j) => j.status != JobStatus.waiting).toList();
    // Optimistic merge for UI.
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    ref.read(queueProvider.notifier).state =
        AsyncData([...inProgress, ...ordered]);

    final err = await ref
        .read(queueProvider.notifier)
        .reorderWaiting(ordered.map((e) => e.id).toList());
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      await ref.read(queueProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final queueAsync = ref.watch(queueProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Queue'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.read(queueProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/jobs/new'),
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add vehicle'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: FadeSlideIn(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Live floor queue',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: _calling ? null : _callNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.inkFaint,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                    ),
                    child: _calling
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Call next'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: queueAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.coral),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    e.toString(),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.danger),
                  ),
                ),
              ),
              data: (jobs) {
                if (jobs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.directions_car_outlined,
                            size: 48,
                            color: AppColors.inkFaint,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Queue is empty',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Add a walk-in vehicle to get started.',
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final inProgress = jobs
                    .where((j) => j.status != JobStatus.waiting)
                    .toList();
                final waiting =
                    jobs.where((j) => j.status == JobStatus.waiting).toList();

                return CustomScrollView(
                  slivers: [
                    if (inProgress.isNotEmpty) ...[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.xs,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            'In progress',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final job = inProgress[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: FadeSlideIn(
                                  delay: Duration(milliseconds: 30 * index),
                                  child: JobQueueTile(
                                    job: job,
                                    index: index,
                                    onTap: () =>
                                        context.push('/jobs/${job.id}'),
                                  ),
                                ),
                              );
                            },
                            childCount: inProgress.length,
                          ),
                        ),
                      ),
                    ],
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.xs,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          waiting.isEmpty
                              ? 'No vehicles waiting'
                              : 'Waiting · drag to reorder',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                    ),
                    if (waiting.isEmpty)
                      const SliverToBoxAdapter(child: SizedBox(height: 24))
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          100,
                        ),
                        sliver: SliverReorderableList(
                          itemCount: waiting.length,
                          onReorder: (oldIndex, newIndex) =>
                              _onReorderWaiting(waiting, oldIndex, newIndex),
                          itemBuilder: (context, index) {
                            final job = waiting[index];
                            return Padding(
                              key: ValueKey(job.id),
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: JobQueueTile(
                                job: job,
                                index: inProgress.length + index,
                                onTap: () => context.push('/jobs/${job.id}'),
                                dragHandle: ReorderableDragStartListener(
                                  index: index,
                                  child: const Padding(
                                    padding:
                                        EdgeInsets.only(left: AppSpacing.xs),
                                    child: Icon(
                                      Icons.drag_handle_rounded,
                                      color: AppColors.inkFaint,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
