import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/job_status.dart';

class JobStatusStepper extends StatelessWidget {
  const JobStatusStepper({
    super.key,
    required this.status,
  });

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (status == JobStatus.cancelled) {
      return Text(
        'Cancelled',
        style: theme.textTheme.titleMedium?.copyWith(color: AppColors.danger),
      );
    }
    if (status == JobStatus.completed) {
      return Text(
        'Completed',
        style: theme.textTheme.titleMedium?.copyWith(color: AppColors.success),
      );
    }

    final current = JobStatus.activePipeline.indexOf(status);

    return Row(
      children: [
        for (var i = 0; i < JobStatus.activePipeline.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                color: i <= current ? AppColors.ink : AppColors.border,
              ),
            ),
          _StepDot(
            label: JobStatus.activePipeline[i].label,
            active: i <= current,
            current: i == current,
          ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.label,
    required this.active,
    required this.current,
  });

  final String label;
  final bool active;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: current ? 18 : 12,
          height: current ? 18 : 12,
          decoration: BoxDecoration(
            color: active ? AppColors.ink : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppColors.ink : AppColors.borderStrong,
              width: 2,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: current ? AppColors.ink : AppColors.inkMuted,
            fontWeight: current ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
