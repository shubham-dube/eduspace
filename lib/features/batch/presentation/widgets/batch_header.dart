// lib/features/batch/presentation/widgets/batch_header.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../home/domain/models/batch_model.dart';

class BatchHeader extends StatelessWidget {
  final Batch batch;
  final bool isCreator;

  const BatchHeader({
    super.key,
    required this.batch,
    required this.isCreator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Batch Name
          Row(
            children: [
              Expanded(
                child: Text(
                  batch.name,
                  style: AppTextStyles.h2Bold,
                ),
              ),
              if (isCreator)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    borderRadius: AppBorders.borderRadiusXS,
                    border: Border.all(
                      color: AppColors.primaryAccent.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified,
                        size: 14,
                        color: AppColors.primaryAccent,
                      ),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        'Owner',
                        style: AppTextStyles.s1Bold.copyWith(
                          color: AppColors.primaryAccent,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          AppSpacing.verticalSpaceMD,

          // Batch Code
          Row(
            children: [
              Icon(Icons.qr_code_2, size: 16, color: AppColors.text3),
              AppSpacing.horizontalSpaceXS,
              Text(
                'Batch Code: ',
                style: AppTextStyles.b2Regular.text3,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryAccent.withOpacity(0.1),
                  borderRadius: AppBorders.borderRadiusXS,
                  border: Border.all(
                    color: AppColors.primaryAccent.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  batch.code,
                  style: AppTextStyles.b2Bold.copyWith(
                    color: AppColors.primaryAccent,
                    letterSpacing: 2,
                  ),
                ),
              ),
              AppSpacing.horizontalSpaceXS,
              IconButton(
                icon: Icon(Icons.copy, size: 16, color: AppColors.text3),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: batch.code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Code copied to clipboard',
                        style: AppTextStyles.b2Regular,
                      ),
                      backgroundColor: AppColors.positive,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorders.borderRadiusSM,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          AppSpacing.verticalSpaceMD,

          // Created Date
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: AppColors.text3),
              AppSpacing.horizontalSpaceXS,
              Text(
                'Created on ${DateFormat('MMM dd, yyyy').format(batch.createdAt)}',
                style: AppTextStyles.b2Regular.text3,
              ),
            ],
          ),

          AppSpacing.verticalSpaceMD,

          // Stats
          Row(
            children: [
              _buildStatItem(
                Icons.school,
                '${batch.teachers.length}',
                'Teachers',
              ),
              AppSpacing.horizontalSpaceXL,
              _buildStatItem(
                Icons.person,
                '${batch.students.length}',
                'Students',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.text3),
        AppSpacing.horizontalSpaceXS,
        Text(value, style: AppTextStyles.b1Bold),
        AppSpacing.horizontalSpaceXS,
        Text(label, style: AppTextStyles.b2Regular.text3),
      ],
    );
  }
}