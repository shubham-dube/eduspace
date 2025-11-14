// lib/features/batch/presentation/widgets/member_list_item.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class MemberListItem extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  final bool isTeacher;
  final bool isCreator;

  const MemberListItem({
    super.key,
    required this.name,
    required this.email,
    this.photoUrl,
    this.isTeacher = false,
    this.isCreator = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusSM,
        border: Border.all(color: AppColors.border1),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: isTeacher
                ? AppColors.primaryAccent.withOpacity(0.2)
                : AppColors.secondaryAccent.withOpacity(0.2),
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl!) : null,
            child: photoUrl == null
                ? Text(
              name[0].toUpperCase(),
              style: AppTextStyles.b1Bold.copyWith(
                color: isTeacher
                    ? AppColors.primaryAccent
                    : AppColors.secondaryAccent,
              ),
            )
                : null,
          ),

          AppSpacing.horizontalSpaceMD,

          // Name & Email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: AppTextStyles.b2Bold,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCreator) ...[
                      AppSpacing.horizontalSpaceXS,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryAccent.withOpacity(0.1),
                          borderRadius: AppBorders.borderRadiusXS,
                          border: Border.all(
                            color: AppColors.primaryAccent.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          'Creator',
                          style: AppTextStyles.s2Regular.copyWith(
                            color: AppColors.primaryAccent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                AppSpacing.verticalSpaceXS,
                Text(
                  email,
                  style: AppTextStyles.s1Regular.text4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          AppSpacing.horizontalSpaceSM,

          // Role Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isTeacher
                  ? AppColors.primaryAccent.withOpacity(0.1)
                  : AppColors.secondaryAccent.withOpacity(0.1),
              borderRadius: AppBorders.borderRadiusXS,
              border: Border.all(
                color: isTeacher
                    ? AppColors.primaryAccent.withOpacity(0.3)
                    : AppColors.secondaryAccent.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTeacher ? Icons.school : Icons.person,
                  size: 12,
                  color: isTeacher
                      ? AppColors.primaryAccent
                      : AppColors.secondaryAccent,
                ),
                AppSpacing.horizontalSpaceXS,
                Text(
                  isTeacher ? 'Teacher' : 'Student',
                  style: AppTextStyles.s2Regular.copyWith(
                    color: isTeacher
                        ? AppColors.primaryAccent
                        : AppColors.secondaryAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}