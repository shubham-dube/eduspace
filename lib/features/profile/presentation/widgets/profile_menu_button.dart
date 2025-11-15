import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? textColor;
  final Widget? trailing;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.textColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border1),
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
                // Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (textColor ?? AppColors.primaryAccent).withOpacity(0.1),
                    borderRadius: AppBorders.borderRadiusSM,
                  ),
                  child: Icon(
                    icon,
                    color: textColor ?? AppColors.primaryAccent,
                    size: 20,
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.b1Bold.copyWith(
                          color: textColor ?? AppColors.text1,
                        ),
                      ),
                      AppSpacing.verticalSpaceXS,
                      Text(
                        subtitle,
                        style: AppTextStyles.s1Regular.text3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Trailing
                trailing ??
                    (onTap != null
                        ? Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppColors.text4,
                    )
                        : const SizedBox()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}