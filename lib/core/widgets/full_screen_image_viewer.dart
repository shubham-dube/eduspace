import 'package:eduspace/core/network/file_download_service.dart';
import 'package:flutter/material.dart' hide Material;
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class FullScreenImageViewer extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String filePath;
  final FileDownloadService fileDownloadService;

  const FullScreenImageViewer({super.key,
    required this.imageUrl,
    required this.title,
    required this.fileDownloadService,
    required this.filePath
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  final TransformationController _transformationController =
  TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.base1,
      appBar: AppBar(
        backgroundColor: AppColors.base1,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: AppTextStyles.b1Bold,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.open_in_new, color: AppColors.text1),
            onPressed: () => _openExternally(),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          transformationController: _transformationController,
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(
            widget.imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                          : null,
                      valueColor:
                      AlwaysStoppedAnimation(AppColors.primaryAccent),
                    ),
                    AppSpacing.verticalSpaceMD,
                    Text(
                      'Loading image...',
                      style: AppTextStyles.b2Regular.text3,
                    ),
                  ],
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      size: 64,
                      color: AppColors.text4,
                    ),
                    AppSpacing.verticalSpaceMD,
                    Text(
                      'Failed to load image',
                      style: AppTextStyles.b1Bold.text3,
                    ),
                    AppSpacing.verticalSpaceXS,
                    Text(
                      error.toString(),
                      style: AppTextStyles.s1Regular.text4,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: AppSpacing.paddingLG,
        decoration: BoxDecoration(
          color: AppColors.base1,
          border: Border(
            top: BorderSide(color: AppColors.border1),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _transformationController.value = Matrix4.identity();
                  },
                  icon: Icon(Icons.zoom_out_map),
                  label: Text('Reset Zoom'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              AppSpacing.horizontalSpaceMD,
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openExternally,
                  icon: Icon(Icons.open_in_browser),
                  label: Text('Open'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openExternally() async {
    try {
      widget.fileDownloadService.openFile(widget.filePath);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }
}