import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class StatsCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const StatsCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(
          color: AppColors.border1,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: AppBorders.borderRadiusSM,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),

          AppSpacing.verticalSpaceMD,

          // Value
          Text(
            value,
            style: AppTextStyles.h2Bold,
          ),

          AppSpacing.verticalSpaceXS,

          // Label
          Text(
            label,
            style: AppTextStyles.s1Regular.text3,
          ),
        ],
      ),
    );
  }
}