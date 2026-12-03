import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/md_card.dart';
import '../../../membership/domain/entities/membership.dart';
import '../../../membership/presentation/providers/membership_providers.dart';
import '../../../services/domain/entities/wash_service.dart';
import '../../../services/presentation/providers/service_providers.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/job_status.dart';
import '../providers/job_providers.dart';
import '../widgets/job_status_chip.dart';
import '../widgets/job_status_stepper.dart';

class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final String jobId;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool _busy = false;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action) async {
    setState(() => _busy = true);
    final err = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  Future<void> _editServices(WashJob job) async {
    final catalog = await ref.read(branchServicesProvider.future);
    final forVehicle = catalog
        .where((s) => s.vehicleType == job.vehicleType && s.isActive)
        .toList();
    final selected = {...job.services.map((e) => e.serviceId)};

    if (!mounted) return;
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Services',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final s in forVehicle)
                    CheckboxListTile(
                      value: selected.contains(s.id),
                      onChanged: (v) {
                        setModal(() {
                          if (v == true) {
                            selected.add(s.id);
                          } else {
                            selected.remove(s.id);
                          }
                        });
                      },
                      title: Text(s.name),
                      subtitle: Text(_currency.format(s.priceIdr)),
                      activeColor: AppColors.coral,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, selected),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(AppSpacing.hitTarget),
                    ),
                    child: const Text('Save services'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result == null || result.isEmpty) return;
    await _run(
      () => ref.read(jobActionsProvider).updateServices(
            jobId: job.id,
            serviceIds: result.toList(),
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ),
    );
  }

  Future<void> _applyMembership(WashJob job) async {
    final codeCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final applied = await showModalBottomSheet<ApplyMembershipResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) {
        String? error;
        List<MembershipLookupResult> hits = const [];
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Apply membership',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: codeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Code',
                      hintText: 'MD-VISIT01',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      hintText: '+62812…',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: () async {
                      final result = await ref
                          .read(membershipActionsProvider)
                          .lookup(
                            branchId: job.branchId,
                            code: codeCtrl.text.trim().isEmpty
                                ? null
                                : codeCtrl.text.trim(),
                            phone: phoneCtrl.text.trim().isEmpty
                                ? null
                                : phoneCtrl.text.trim(),
                          );
                      setModal(() {
                        if (!result.isOk) {
                          error = result.error;
                          hits = const [];
                        } else {
                          error = null;
                          hits = result.value ?? const [];
                          if (hits.isEmpty) {
                            error = 'No membership found';
                          }
                        }
                      });
                    },
                    child: const Text('Lookup'),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(error!,
                        style: const TextStyle(color: AppColors.danger)),
                  ],
                  for (final hit in hits)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(hit.membership.code),
                      subtitle: Text(
                        [
                          if (hit.remaining.visitsRemaining != null)
                            '${hit.remaining.visitsRemaining} visits left',
                          if (hit.remaining.expiresAt != null)
                            'exp ${hit.remaining.expiresAt}',
                          hit.remaining.usable ? 'usable' : 'not usable',
                        ].join(' · '),
                      ),
                      trailing: FilledButton(
                        onPressed: !hit.remaining.usable
                            ? null
                            : () async {
                                final applied = await ref
                                    .read(membershipActionsProvider)
                                    .applyToJob(
                                      jobId: job.id,
                                      membershipId: hit.membership.id,
                                      code: hit.membership.code,
                                    );
                                if (!context.mounted) return;
                                if (!applied.isOk) {
                                  setModal(() => error = applied.error);
                                  return;
                                }
                                Navigator.pop(context, applied.value);
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.coral,
                        ),
                        child: const Text('Apply'),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
    if (applied != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Covered ${_currency.format(applied.coveredIdr)} · payable ${_currency.format(applied.payableIdr)}',
          ),
        ),
      );
    }
  }

  Future<void> _completeCash(WashJob job) async {
    final due = job.amountDueIdr;
    final paid = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cash payment'),
          content: Text(
            due == 0
                ? 'Membership covers this job. Mark complete with Rp 0?'
                : 'Collect ${_currency.format(due)} and mark this job complete?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, due),
              style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
              child: const Text('Confirm cash'),
            ),
          ],
        );
      },
    );
    if (paid == null) return;
    await _run(
      () => ref.read(jobActionsProvider).completeCash(job.id, paid),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final async = ref.watch(jobDetailProvider(widget.jobId));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Job'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/queue');
            }
          },
        ),
      ),
      body: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.coral),
        ),
        error: (e, _) => Center(
          child: Text(
            '$e',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.danger),
          ),
        ),
        data: (job) {
          if (_notes.text.isEmpty && (job.notes?.isNotEmpty ?? false)) {
            _notes.text = job.notes!;
          }
          final next = job.status.next;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              FadeSlideIn(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        job.plateNumber,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    JobStatusChip(status: job.status),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              FadeSlideIn(
                delay: const Duration(milliseconds: 40),
                child: Text(
                  job.vehicleType == VehicleType.motorcycle
                      ? 'Motorcycle'
                      : 'Car',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: MdCard(
                  child: JobStatusStepper(status: job.status),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                delay: const Duration(milliseconds: 80),
                child: Row(
                  children: [
                    Text('Services', style: theme.textTheme.titleLarge),
                    const Spacer(),
                    if (!job.status.isTerminal)
                      TextButton(
                        onPressed: _busy ? null : () => _editServices(job),
                        child: const Text('Edit'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < job.services.length; i++)
                FadeSlideIn(
                  delay: Duration(milliseconds: 90 + i * 20),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: MdCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              job.services[i].name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            _currency.format(job.services[i].priceIdr),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (job.services.isEmpty)
                Text(
                  'No services selected.',
                  style: theme.textTheme.bodyMedium,
                ),
              const SizedBox(height: AppSpacing.md),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: TextField(
                  controller: _notes,
                  maxLines: 3,
                  enabled: !job.status.isTerminal,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Add floor notes…',
                    alignLabelWithHint: true,
                  ),
                  onEditingComplete: () {
                    if (job.status.isTerminal) return;
                    _run(
                      () => ref.read(jobActionsProvider).updateServices(
                            jobId: job.id,
                            serviceIds:
                                job.services.map((e) => e.serviceId).toList(),
                            notes: _notes.text.trim(),
                          ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                delay: const Duration(milliseconds: 160),
                child: MdCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('Total', style: theme.textTheme.titleMedium),
                          const Spacer(),
                          Text(
                            _currency.format(job.totalIdr),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Text(
                            job.membershipId == null ? 'Payable' : 'Payable (membership)',
                            style: theme.textTheme.titleMedium,
                          ),
                          const Spacer(),
                          Text(
                            _currency.format(job.amountDueIdr),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: job.membershipId == null
                                  ? AppColors.ink
                                  : AppColors.coralDeep,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (!job.status.isTerminal) ...[
                const SizedBox(height: AppSpacing.sm),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 165),
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _applyMembership(job),
                    icon: const Icon(Icons.card_membership_outlined),
                    label: Text(
                      job.membershipId == null
                          ? 'Apply membership'
                          : 'Change membership',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                    ),
                  ),
                ),
              ],
              if (job.payment != null) ...[
                const SizedBox(height: AppSpacing.sm),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 170),
                  child: Text(
                    'Paid ${_currency.format(job.payment!.amountIdr)} · ${job.payment!.method}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              if (next != null)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  child: SizedBox(
                    width: double.infinity,
                    height: AppSpacing.hitTarget,
                    child: FilledButton(
                      onPressed: _busy
                          ? null
                          : () => _run(
                                () => ref
                                    .read(jobActionsProvider)
                                    .advance(job.id, next),
                              ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: Text('Mark ${next.label.toLowerCase()}'),
                    ),
                  ),
                ),
              if (job.status == JobStatus.ready) ...[
                const SizedBox(height: AppSpacing.sm),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: SizedBox(
                    width: double.infinity,
                    height: AppSpacing.hitTarget,
                    child: FilledButton(
                      onPressed: _busy ? null : () => _completeCash(job),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: const Text('Complete with cash'),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
