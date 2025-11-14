// lib/features/materials/presentation/widgets/material_card.dart

import 'package:flutter/material.dart' hide Material;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domain/models/material_model.dart';
import '../../domain/services/supabase_storage_service.dart';

class MaterialCard extends StatelessWidget {
  final Material material;
  final bool canDelete;
  final VoidCallback? onDelete;

  const MaterialCard({
    super.key,
    required this.material,
    this.canDelete = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // File Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryAccent.withOpacity(0.1),
                  borderRadius: AppBorders.borderRadiusSM,
                ),
                child: Center(
                  child: Text(
                    SupabaseStorageService.getFileIcon(material.fileName),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),

              AppSpacing.horizontalSpaceMD,

              // Title and Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.title,
                      style: AppTextStyles.b1Bold,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.verticalSpaceXS,
                    Text(
                      material.fileName,
                      style: AppTextStyles.s1Regular.text4,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Delete Button
              if (canDelete)
                IconButton(
                  icon: Icon(Icons.delete_outline, color: AppColors.negative, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: onDelete,
                ),
            ],
          ),

          if (material.description != null && material.description!.isNotEmpty) ...[
            AppSpacing.verticalSpaceMD,
            Text(
              material.description!,
              style: AppTextStyles.b2Regular.text3,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          AppSpacing.verticalSpaceMD,

          // Footer Row
          Row(
            children: [
              // File Size
              Icon(Icons.file_present, size: 14, color: AppColors.text4),
              AppSpacing.horizontalSpaceXS,
              Text(
                SupabaseStorageService.getFileSizeString(material.fileSize),
                style: AppTextStyles.s1Regular.text4,
              ),

              AppSpacing.horizontalSpaceMD,

              // Upload Date
              Icon(Icons.calendar_today, size: 14, color: AppColors.text4),
              AppSpacing.horizontalSpaceXS,
              Text(
                DateFormat('MMM dd, yyyy').format(material.uploadedAt),
                style: AppTextStyles.s1Regular.text4,
              ),

              const Spacer(),

              // Download Button
              ElevatedButton.icon(
                onPressed: () => _downloadFile(context),
                icon: Icon(Icons.download, size: 16),
                label: Text('Open'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  foregroundColor: AppColors.text1,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: AppTextStyles.s1Bold,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorders.borderRadiusXS,
                  ),
                ),
              ),
            ],
          ),

          AppSpacing.verticalSpaceSM,

          // Uploader Info
          Row(
            children: [
              Icon(Icons.person, size: 14, color: AppColors.text4),
              AppSpacing.horizontalSpaceXS,
              Text(
                'Uploaded by ${material.uploaderName}',
                style: AppTextStyles.s1Regular.text4,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _downloadFile(BuildContext context) async {
    try {
      final uri = Uri.parse(material.fileUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open file'),
              backgroundColor: AppColors.negative,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening file: $e'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }
}