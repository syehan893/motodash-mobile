import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/md_card.dart';
import '../../../../shared/widgets/md_list_row.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../branch/presentation/providers/branch_providers.dart';
import '../../domain/entities/membership.dart';
import '../providers/membership_providers.dart';

class MembershipHubScreen extends ConsumerWidget {
  const MembershipHubScreen({super.key});

  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isOwner = user?.isOwner ?? false;
    final packagesAsync = ref.watch(membershipPackagesProvider);
    final membersAsync = ref.watch(branchMembershipsProvider);
    final branch = ref.watch(selectedBranchProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Membership'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
              onPressed: () => _showCreatePackage(context, ref),
              backgroundColor: AppColors.coral,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New package'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          100,
        ),
        children: [
          FadeSlideIn(
            child: Text(
              isOwner ? 'Packages & members' : 'Branch memberships',
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
            child: Text(
              branch == null
                  ? 'Select a branch to manage memberships.'
                  : 'Active at ${branch.name}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: Text('Packages', style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: AppSpacing.sm),
          packagesAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.coral),
            ),
            error: (e, _) => Text('$e',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.danger)),
            data: (packages) {
              final visible = isOwner
                  ? packages
                  : packages.where((p) => p.isActive).toList();
              if (visible.isEmpty) {
                return Text('No packages yet.',
                    style: theme.textTheme.bodyMedium);
              }
              return Column(
                children: [
                  for (var i = 0; i < visible.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 70 + i * 20),
                        child: _PackageCard(
                          package: visible[i],
                          price: _currency.format(visible[i].priceIdr),
                          isOwner: isOwner,
                          onIssue: isOwner
                              ? () => _showIssue(context, ref, visible[i])
                              : null,
                          onDeactivate: isOwner && visible[i].isActive
                              ? () async {
                                  final err = await ref
                                      .read(membershipActionsProvider)
                                      .deactivatePackage(visible[i].id);
                                  if (context.mounted && err != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                  }
                                }
                              : null,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Text('Active members', style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: AppSpacing.sm),
          membersAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.coral),
              ),
            ),
            error: (e, _) => Text('$e',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.danger)),
            data: (members) {
              if (members.isEmpty) {
                return Text(
                  'No active memberships at this branch.',
                  style: theme.textTheme.bodyMedium,
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < members.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 130 + i * 20),
                        child: MdListRow(
                          title: members[i].code,
                          subtitle: [
                            members[i].customerName ?? 'Guest',
                            if (members[i].visitsRemaining != null)
                              '${members[i].visitsRemaining} visits left',
                            if (members[i].expiresAt != null)
                              'exp ${DateFormat.MMMd().format(members[i].expiresAt!)}',
                          ].join(' · '),
                          trailing: isOwner
                              ? IconButton(
                                  tooltip: 'Cancel',
                                  onPressed: () async {
                                    final err = await ref
                                        .read(membershipActionsProvider)
                                        .cancel(members[i].id);
                                    if (context.mounted && err != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text(err)),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.cancel_outlined,
                                    color: AppColors.danger,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showCreatePackage(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '150000');
    final quotaCtrl = TextEditingController(text: '5');
    var type = MembershipPackageType.visitBased;

    final ok = await showModalBottomSheet<bool>(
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
                MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('New package',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<MembershipPackageType>(
                    value: type,
                    items: MembershipPackageType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModal(() => type = v!),
                    decoration: const InputDecoration(labelText: 'Type'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Price (IDR)'),
                  ),
                  if (type == MembershipPackageType.visitBased) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: quotaCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Visit quota'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      minimumSize:
                          const Size.fromHeight(AppSpacing.hitTarget),
                    ),
                    child: const Text('Create'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (ok != true) return;
    final err = await ref.read(membershipActionsProvider).createPackage(
          CreatePackageInput(
            name: nameCtrl.text.trim(),
            type: type,
            priceIdr: int.tryParse(priceCtrl.text) ?? 0,
            visitQuota: type == MembershipPackageType.visitBased
                ? int.tryParse(quotaCtrl.text)
                : null,
            durationDays:
                type == MembershipPackageType.durationUnlimited ? 30 : null,
            applicableServiceNames: type == MembershipPackageType.visitBased
                ? const ['Basic Car Wash']
                : const ['Motorcycle Wash'],
          ),
        );
    if (context.mounted && err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  Future<void> _showIssue(
    BuildContext context,
    WidgetRef ref,
    MembershipPackage package,
  ) async {
    final branch = ref.read(selectedBranchProvider);
    if (branch == null) return;
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final codeCtrl = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) {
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
              Text('Issue ${package.name}',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Customer name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Code (optional)',
                  hintText: 'Auto-generated if empty',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  minimumSize: const Size.fromHeight(AppSpacing.hitTarget),
                ),
                child: const Text('Issue membership'),
              ),
            ],
          ),
        );
      },
    );
    if (ok != true) return;
    final err = await ref.read(membershipActionsProvider).issue(
          IssueMembershipInput(
            packageId: package.id,
            branchId: branch.id,
            customerName: nameCtrl.text.trim().isEmpty
                ? null
                : nameCtrl.text.trim(),
            customerPhone: phoneCtrl.text.trim().isEmpty
                ? null
                : phoneCtrl.text.trim(),
            code: codeCtrl.text.trim().isEmpty ? null : codeCtrl.text.trim(),
          ),
        );
    if (context.mounted && err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.price,
    required this.isOwner,
    this.onIssue,
    this.onDeactivate,
  });

  final MembershipPackage package;
  final String price;
  final bool isOwner;
  final VoidCallback? onIssue;
  final VoidCallback? onDeactivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MdCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  package.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                price,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              package.type.label,
              if (package.visitQuota != null) '${package.visitQuota} visits',
              if (package.durationDays != null)
                '${package.durationDays} days',
              if (!package.isActive) 'Inactive',
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.inkMuted,
            ),
          ),
          if (isOwner) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (onIssue != null)
                  TextButton(onPressed: onIssue, child: const Text('Issue')),
                if (onDeactivate != null)
                  TextButton(
                    onPressed: onDeactivate,
                    child: Text(
                      'Deactivate',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
