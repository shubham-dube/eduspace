import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(
          color: AppColors.border1,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusMD,
          child: Padding(
            padding: AppSpacing.paddingLG,
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite2,
                    borderRadius: AppBorders.borderRadiusSM,
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryAccent,
                    size: 24,
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.b1Bold,
                      ),
                      AppSpacing.verticalSpaceXS,
                      Text(
                        description,
                        style: AppTextStyles.b2Regular.text3,
                      ),
                    ],
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Arrow Icon
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.text4,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}