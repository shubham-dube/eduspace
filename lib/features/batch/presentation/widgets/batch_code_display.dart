// lib/features/batch/presentation/widgets/batch_code_display.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class BatchCodeDisplay extends StatelessWidget {
  final String code;

  const BatchCodeDisplay({
    super.key,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.qr_code_2, color: AppColors.primaryAccent, size: 20),
              AppSpacing.horizontalSpaceXS,
              Text(
                'Batch Code',
                style: AppTextStyles.b2Regular.text3,
              ),
            ],
          ),
          AppSpacing.verticalSpaceMD,

          // Code Display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryAccent.withOpacity(0.1),
              borderRadius: AppBorders.borderRadiusSM,
              border: Border.all(
                color: AppColors.primaryAccent.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Text(
              code,
              style: AppTextStyles.h2Bold.copyWith(
                color: AppColors.primaryAccent,
                letterSpacing: 4,
              ),
            ),
          ),

          AppSpacing.verticalSpaceMD,

          // Copy Button
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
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
            icon: Icon(Icons.copy, size: 18),
            label: Text('Copy Code'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryAccent,
              side: BorderSide(color: AppColors.border2),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),

          AppSpacing.verticalSpaceXS,

          Text(
            'Share this code with students',
            style: AppTextStyles.s1Regular.text4,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}