import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domain/models/batch_model.dart';
import 'batch_card.dart';

class BatchListSection extends StatelessWidget {
  final List<Batch> batches;
  final String userRole; // 'teacher' or 'student'
  final VoidCallback? onCreateBatch;
  final VoidCallback? onJoinBatch;

  const BatchListSection({
    super.key,
    required this.batches,
    required this.userRole,
    this.onCreateBatch,
    this.onJoinBatch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              userRole == 'teacher' ? 'My Batches' : 'Joined Batches',
              style: AppTextStyles.h3Bold,
            ),
            if (batches.isNotEmpty)
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('View All - Coming Soon')),
                  );
                },
                child: Text(
                  'View All',
                  style: AppTextStyles.b2Bold.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
          ],
        ),

        AppSpacing.verticalSpaceMD,

        // Batches List or Empty State
        if (batches.isEmpty)
          _buildEmptyState(context)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: batches.length > 3 ? 3 : batches.length, // Show max 3
            separatorBuilder: (_, __) => AppSpacing.verticalSpaceMD,
            itemBuilder: (context, index) {
              return BatchCard(
                batch: batches[index],
                userRole: userRole,
                onTap: () {
                  // TODO: Navigate to batch details
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Batch Details - Coming Soon'),
                    ),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingXXL,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(
          color: AppColors.border1,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite2,
              borderRadius: AppBorders.borderRadiusLG,
            ),
            child: Icon(
              Icons.class_outlined,
              size: 32,
              color: AppColors.text4,
            ),
          ),
          AppSpacing.verticalSpaceLG,
          Text(
            userRole == 'teacher'
                ? 'No batches yet'
                : 'Not in any batch yet',
            style: AppTextStyles.b1Bold,
          ),
          AppSpacing.verticalSpaceXS,
          Text(
            userRole == 'teacher'
                ? 'Create your first batch to get started'
                : 'Join a batch to access materials and assignments',
            style: AppTextStyles.b2Regular.text3,
            textAlign: TextAlign.center,
          ),
          AppSpacing.verticalSpaceLG,
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: userRole == 'teacher' ? onCreateBatch : onJoinBatch,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorders.borderRadiusSM,
                ),
              ),
              child: Text(
                userRole == 'teacher' ? 'Create Batch' : 'Join Batch',
                style: AppTextStyles.b2Bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}