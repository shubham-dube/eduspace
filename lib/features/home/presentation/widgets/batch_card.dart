// lib/features/home/presentation/widgets/batch_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../batch/presentation/screens/batch_details_screen.dart';
import '../../domain/models/batch_model.dart';

class BatchCard extends StatelessWidget {
  final Batch batch;
  final bool isTeacher;

  const BatchCard({
    super.key,
    required this.batch,
    this.isTeacher = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BatchDetailsScreen(batchId: batch.batchId),
          ),
        );
      },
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
                    batch.name,
                    style: AppTextStyles.b1Bold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.text4,
                ),
              ],
            ),
            AppSpacing.verticalSpaceSM,
            Row(
              children: [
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
                  child: Text(
                    batch.code,
                    style: AppTextStyles.s1Bold.copyWith(
                      color: isTeacher
                          ? AppColors.primaryAccent
                          : AppColors.secondaryAccent,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(Icons.people, size: 14, color: AppColors.text4),
                AppSpacing.horizontalSpaceXS,
                Text(
                  '${batch.students.length} students',
                  style: AppTextStyles.s1Regular.text4,
                ),
              ],
            ),
            if (isTeacher) ...[
              AppSpacing.verticalSpaceSM,
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: AppColors.text4),
                  AppSpacing.horizontalSpaceXS,
                  Text(
                    DateFormat('MMM dd, yyyy').format(batch.createdAt),
                    style: AppTextStyles.s1Regular.text4,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}