import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/md_card.dart';
import '../../domain/entities/branch.dart';

class BranchTile extends StatelessWidget {
  const BranchTile({
    super.key,
    required this.branch,
    required this.selected,
    required this.onTap,
  });

  final Branch branch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MdCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.easeOut,
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.ink : AppColors.canvas,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Text(
              branch.code,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branch.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (branch.address != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    branch.address!,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          AnimatedScale(
            scale: selected ? 1 : 0.85,
            duration: AppMotion.fast,
            curve: AppMotion.spring,
            child: Icon(
              Icons.check_circle_rounded,
              color: selected ? AppColors.coral : AppColors.canvasAlt,
            ),
          ),
        ],
      ),
    );
  }
}
