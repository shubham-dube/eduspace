import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class RecentBatchesSection extends StatelessWidget {
  final String userRole; // 'teacher' or 'student'
  final String userId;

  const RecentBatchesSection({
    super.key,
    required this.userRole,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: Fetch batches from Firestore
    final batches = <dynamic>[]; // Empty for now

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
            TextButton(
              onPressed: () {
                // TODO: Navigate to all batches
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('View All - Coming Soon')),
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

        // Batches List
        if (batches.isEmpty)
          _buildEmptyState(context)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: batches.length,
            separatorBuilder: (_, __) => AppSpacing.verticalSpaceMD,
            itemBuilder: (context, index) {
              // TODO: Build batch card
              return Container();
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
              onPressed: () {
                // TODO: Navigate to create/join batch
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      userRole == 'teacher'
                          ? 'Create Batch - Coming Soon'
                          : 'Join Batch - Coming Soon',
                    ),
                  ),
                );
              },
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