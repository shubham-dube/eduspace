import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domains/models/test_model.dart';


class TestCard extends StatelessWidget {
  final TestModel test;
  final AppUser currentUser;
  final VoidCallback onTap;

  const TestCard({
    super.key,
    required this.test,
    required this.currentUser,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppBorders.borderRadiusMD,
      child: Container(
        padding: AppSpacing.paddingMD,
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite1,
          borderRadius: AppBorders.borderRadiusMD,
          border: Border.all(color: AppColors.border1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildTypeBadge(),
                const Spacer(),
                _buildStatusBadge(),
              ],
            ),
            AppSpacing.verticalSpaceMD,
            Text(
              test.title,
              style: AppTextStyles.b1Bold.text1,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            AppSpacing.verticalSpaceSM,
            Text(
              test.description,
              style: AppTextStyles.b2Regular.text3,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            AppSpacing.verticalSpaceMD,
            Row(
              children: [
                _buildInfoChip(
                  Icons.calendar_today,
                  DateFormat('MMM dd').format(test.scheduledDate),
                ),
                AppSpacing.horizontalSpaceSM,
                _buildInfoChip(
                  Icons.timer,
                  '${test.duration} min',
                ),
                AppSpacing.horizontalSpaceSM,
                _buildInfoChip(
                  Icons.grade,
                  '${test.totalMarks} marks',
                ),
              ],
            ),
            AppSpacing.verticalSpaceSM,
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 14,
                  color: AppColors.text4,
                ),
                AppSpacing.horizontalSpaceXS,
                Expanded(
                  child: Text(
                    test.creatorName,
                    style: AppTextStyles.s2Regular.text4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondaryAccent.withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusXS,
        border: Border.all(color: AppColors.secondaryAccent.withOpacity(0.3)),
      ),
      child: Text(
        test.typeDisplayName,
        style: AppTextStyles.s2Regular.copyWith(
          color: AppColors.secondaryAccent,
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isUpcoming = test.isUpcoming;
    final isToday = test.isToday;

    Color badgeColor;
    String badgeText;

    if (isToday) {
      badgeColor = AppColors.negative;
      badgeText = 'Today';
    } else if (isUpcoming) {
      badgeColor = AppColors.positive;
      badgeText = '${test.daysUntil}d';
    } else {
      badgeColor = AppColors.text3;
      badgeText = 'Done';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusXS,
        border: Border.all(color: badgeColor.withOpacity(0.3)),
      ),
      child: Text(
        badgeText,
        style: AppTextStyles.s2Regular.copyWith(color: badgeColor),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite2,
        borderRadius: AppBorders.borderRadiusXS,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: AppColors.text3,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.s2Regular.text3,
          ),
        ],
      ),
    );
  }
}