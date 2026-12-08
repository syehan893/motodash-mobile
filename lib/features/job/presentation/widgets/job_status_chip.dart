import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/job_status.dart';

class JobStatusChip extends StatelessWidget {
  const JobStatusChip({super.key, required this.status});

  final JobStatus status;

  Color get _bg => switch (status) {
        JobStatus.waiting => AppColors.canvasAlt,
        JobStatus.washing => const Color(0xFFE8F0FE),
        JobStatus.drying => const Color(0xFFFFF4E5),
        JobStatus.ready => const Color(0xFFE6F4EA),
        JobStatus.completed => AppColors.coralSoft,
        JobStatus.cancelled => AppColors.dangerSoft,
      };

  Color get _fg => switch (status) {
        JobStatus.waiting => AppColors.inkMuted,
        JobStatus.washing => const Color(0xFF1A73E8),
        JobStatus.drying => const Color(0xFFB06000),
        JobStatus.ready => AppColors.success,
        JobStatus.completed => AppColors.coralDeep,
        JobStatus.cancelled => AppColors.danger,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: _fg,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
