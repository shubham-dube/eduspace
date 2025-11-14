import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domain/models/batch_model.dart';

class BatchCard extends StatelessWidget {
  final Batch batch;
  final String userRole;
  final VoidCallback onTap;

  const BatchCard({
    super.key,
    required this.batch,
    required this.userRole,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Batch Icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent.withOpacity(0.1),
                        borderRadius: AppBorders.borderRadiusSM,
                      ),
                      child: Icon(
                        Icons.class_outlined,
                        color: AppColors.primaryAccent,
                        size: 24,
                      ),
                    ),

                    AppSpacing.horizontalSpaceMD,

                    // Batch Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            batch.name,
                            style: AppTextStyles.b1Bold,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AppSpacing.verticalSpaceXS,
                          Row(
                            children: [
                              Icon(
                                Icons.code,
                                size: 14,
                                color: AppColors.text4,
                              ),
                              AppSpacing.horizontalSpaceXS,
                              Text(
                                batch.code,
                                style: AppTextStyles.s1Bold.copyWith(
                                  color: AppColors.secondaryAccent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Arrow
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppColors.text4,
                    ),
                  ],
                ),

                AppSpacing.verticalSpaceMD,

                // Stats Row
                Container(
                  padding: AppSpacing.paddingMD,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite2,
                    borderRadius: AppBorders.borderRadiusXS,
                  ),
                  child: Row(
                    children: [
                      _buildStat(
                        icon: Icons.people_outline,
                        label: 'Students',
                        value: '${batch.studentCount}',
                      ),

                      if (userRole == 'teacher') ...[
                        AppSpacing.horizontalSpaceLG,
                        _buildStat(
                          icon: Icons.calendar_today_outlined,
                          label: 'Created',
                          value: _formatDate(batch.createdAt),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.text3),
        AppSpacing.horizontalSpaceXS,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.s2Regular.text4,
            ),
            Text(
              value,
              style: AppTextStyles.s1Bold.text2,
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM d').format(date);
  }
}