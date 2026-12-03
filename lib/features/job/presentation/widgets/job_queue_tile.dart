import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/md_card.dart';
import '../../../services/domain/entities/wash_service.dart';
import '../../domain/entities/job.dart';
import 'job_status_chip.dart';

class JobQueueTile extends StatelessWidget {
  const JobQueueTile({
    super.key,
    required this.job,
    required this.index,
    this.onTap,
    this.dragHandle,
  });

  final WashJob job;
  final int index;
  final VoidCallback? onTap;
  final Widget? dragHandle;

  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final services = job.services.map((s) => s.name).join(' · ');

    return MdCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Text(
              '${index + 1}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        job.plateNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    JobStatusChip(status: job.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  job.vehicleType == VehicleType.motorcycle
                      ? 'Motorcycle'
                      : 'Car',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                if (services.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    services,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _currency.format(job.totalIdr),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (dragHandle != null) ...[
            const SizedBox(width: AppSpacing.xs),
            dragHandle!,
          ],
        ],
      ),
    );
  }
}
