import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/branch_providers.dart';
import '../widgets/branch_tile.dart';

class BranchSwitcherScreen extends ConsumerWidget {
  const BranchSwitcherScreen({super.key, this.selectOnly = false});

  /// When true (post-login), selecting a branch navigates to home.
  final bool selectOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final branchesAsync = ref.watch(branchesProvider);
    final active = ref.watch(selectedBranchProvider);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.softCanvas),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!selectOnly)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                FadeSlideIn(
                  child: Text(
                    'Select branch',
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: Text(
                    user == null
                        ? 'Choose the location you are operating today.'
                        : 'Hi ${user.name.split(' ').first} — choose where you work today.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: branchesAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, _) => Center(
                      child: Text(
                        error.toString(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                    data: (branches) {
                      if (branches.isEmpty) {
                        return Center(
                          child: Text(
                            'No branches assigned to your account.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        );
                      }

                      return ListView.separated(
                        itemCount: branches.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final branch = branches[index];
                          final selected = active?.id == branch.id;
                          return FadeSlideIn(
                            delay: Duration(milliseconds: 80 + (index * 50)),
                            child: BranchTile(
                              branch: branch,
                              selected: selected,
                              onTap: () async {
                                await ref
                                    .read(activeBranchProvider.notifier)
                                    .select(branch);
                                if (!context.mounted) return;
                                if (selectOnly) {
                                  context.go('/home');
                                } else {
                                  context.pop();
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                AnimatedOpacity(
                  opacity: active == null ? 0 : 1,
                  duration: AppMotion.fast,
                  child: active == null
                      ? const SizedBox.shrink()
                      : Text(
                          'Active: ${active.name}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium,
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
