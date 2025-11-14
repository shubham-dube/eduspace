import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domain/models/homework_model.dart';

class HomeworkCard extends StatelessWidget {
  final HomeworkModel homework;
  final AppUser currentUser;
  final VoidCallback onTap;

  const HomeworkCard({
    super.key,
    required this.homework,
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
                Expanded(
                  child: Text(
                    homework.title,
                    style: AppTextStyles.b1Bold.text1,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppSpacing.horizontalSpaceSM,
                _buildStatusBadge(),
              ],
            ),
            AppSpacing.verticalSpaceSM,
            Text(
              homework.description,
              style: AppTextStyles.b2Regular.text3,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            AppSpacing.verticalSpaceMD,
            Row(
              children: [
                _buildInfoChip(
                  Icons.calendar_today,
                  'Due: ${DateFormat('MMM dd').format(homework.dueDate)}',
                ),
                AppSpacing.horizontalSpaceSM,
                if (homework.fileUrl != null)
                  _buildInfoChip(
                    Icons.attach_file,
                    'Attachment',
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
                Text(
                  homework.creatorName,
                  style: AppTextStyles.s2Regular.text4,
                ),
                const Spacer(),
                Text(
                  DateFormat('hh:mm a').format(homework.createdAt),
                  style: AppTextStyles.s2Regular.text4,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isOverdue = homework.isOverdue;
    final isDueToday = homework.isDueToday;

    Color badgeColor;
    String badgeText;

    if (isOverdue) {
      badgeColor = AppColors.negative;
      badgeText = 'Overdue';
    } else if (isDueToday) {
      badgeColor = AppColors.secondaryAccent;
      badgeText = 'Today';
    } else {
      badgeColor = AppColors.positive;
      badgeText = '${homework.daysRemaining}d';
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