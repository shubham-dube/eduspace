import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domains/models/test_model.dart';

class TestSubmissionCard extends StatelessWidget {
  final TestSubmission submission;
  final VoidCallback onTap;

  const TestSubmissionCard({
    super.key,
    required this.submission,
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
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      submission.studentName[0].toUpperCase(),
                      style: AppTextStyles.h3Bold.copyWith(
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ),
                ),
                AppSpacing.horizontalSpaceMD,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        submission.studentName,
                        style: AppTextStyles.b1Bold.text1,
                      ),
                      AppSpacing.verticalSpaceXS,
                      Text(
                        DateFormat('MMM dd, yyyy - hh:mm a')
                            .format(submission.submittedAt),
                        style: AppTextStyles.s2Regular.text3,
                      ),
                    ],
                  ),
                ),
                if (submission.score != null) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${submission.score}',
                        style: AppTextStyles.h3Bold.copyWith(
                          color: _getScoreColor(submission.score!),
                        ),
                      ),
                      if (submission.grade != null) ...[
                        AppSpacing.verticalSpaceXS,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getScoreColor(submission.score!)
                                .withOpacity(0.1),
                            borderRadius: AppBorders.borderRadiusXS,
                            border: Border.all(
                              color: _getScoreColor(submission.score!)
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            submission.grade!,
                            style: AppTextStyles.s1Bold.copyWith(
                              color: _getScoreColor(submission.score!),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.text4.withOpacity(0.1),
                      borderRadius: AppBorders.borderRadiusXS,
                      border: Border.all(
                        color: AppColors.text4.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      'Pending',
                      style: AppTextStyles.s1Bold.copyWith(
                        color: AppColors.text3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (submission.feedback != null) ...[
              AppSpacing.verticalSpaceMD,
              Container(
                padding: AppSpacing.paddingSM,
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite2,
                  borderRadius: AppBorders.borderRadiusXS,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.comment,
                      size: 14,
                      color: AppColors.text3,
                    ),
                    AppSpacing.horizontalSpaceXS,
                    Expanded(
                      child: Text(
                        submission.feedback!,
                        style: AppTextStyles.s2Regular.text2,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            AppSpacing.verticalSpaceSM,
            Row(
              children: [
                const Icon(
                  Icons.insert_drive_file,
                  size: 14,
                  color: AppColors.primaryAccent,
                ),
                AppSpacing.horizontalSpaceXS,
                Expanded(
                  child: Text(
                    submission.fileName,
                    style: AppTextStyles.s2Regular.text3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColors.text4,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 75) {
      return AppColors.positive;
    } else if (score >= 50) {
      return AppColors.secondaryAccent;
    } else {
      return AppColors.negative;
    }
  }
}