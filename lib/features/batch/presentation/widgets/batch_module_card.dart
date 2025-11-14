// lib/features/batch/presentation/widgets/batch_module_card.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class BatchModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;
  final int? count;

  const BatchModuleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppBorders.borderRadiusMD,
      child: Container(
        padding: AppSpacing.paddingLG,
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite1,
          borderRadius: AppBorders.borderRadiusMD,
          border: Border.all(color: AppColors.border1),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: AppBorders.borderRadiusSM,
              ),
              child: Icon(icon, color: color, size: 24),
            ),

            AppSpacing.horizontalSpaceMD,

            // Title & Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.b1Bold),
                  AppSpacing.verticalSpaceXS,
                  Text(
                    description,
                    style: AppTextStyles.s1Regular.text4,
                  ),
                ],
              ),
            ),

            // Count Badge or Arrow
            if (count != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: AppBorders.borderRadiusXS,
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(
                  count.toString(),
                  style: AppTextStyles.b2Bold.copyWith(color: color),
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.text4,
              ),
          ],
        ),
      ),
    );
  }
}