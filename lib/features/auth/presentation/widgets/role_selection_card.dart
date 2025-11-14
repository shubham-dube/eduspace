import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class RoleSelectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleSelectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surfaceWhite2 : AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusLG,
        border: Border.all(
          color: isSelected ? AppColors.primaryAccent : AppColors.border1,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusLG,
          child: Padding(
            padding: AppSpacing.paddingLG,
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryAccent.withOpacity(0.1)
                        : AppColors.surfaceWhite2,
                    borderRadius: AppBorders.borderRadiusSM,
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: isSelected
                        ? AppColors.primaryAccent
                        : AppColors.text3,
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
                        style: AppTextStyles.b1Bold.copyWith(
                          color: isSelected
                              ? AppColors.text1
                              : AppColors.text2,
                        ),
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

                // Checkmark
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.primaryAccent
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryAccent
                          : AppColors.border2,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.text1,
                  )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}