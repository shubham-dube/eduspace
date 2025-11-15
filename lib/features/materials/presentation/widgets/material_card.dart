import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/network/file_download_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../../core/widgets/full_screen_image_viewer.dart';
import '../../domain/models/material_model.dart' as material_model;
import '../../domain/services/supabase_storage_service.dart';

class MaterialCard extends StatefulWidget {
  final material_model.Material material;
  final bool canDelete;
  final VoidCallback? onDelete;

  const MaterialCard({
    super.key,
    required this.material,
    this.canDelete = false,
    this.onDelete,
  });

  @override
  State<MaterialCard> createState() => _MaterialCardState();
}

class _MaterialCardState extends State<MaterialCard> {
  final FileDownloadService _downloadService = FileDownloadService();
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _downloadedFilePath;

  bool get _isImage {
    final ext = widget.material.fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(ext);
  }

  bool get _isPDF {
    return widget.material.fileName.toLowerCase().endsWith('.pdf');
  }

  bool get _isVideo {
    final ext = widget.material.fileName.toLowerCase().split('.').last;
    return ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
  }

  @override
  void initState() {
    super.initState();
    _checkFileExists();
  }

  Future<void> _checkFileExists() async {
    final filePath = await _downloadService.getFilePath(widget.material.fileName);
    if (mounted) {
      setState(() {
        _downloadedFilePath = filePath;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isDownloading ? null : () => _handleCardTap(context),
          borderRadius: AppBorders.borderRadiusMD,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail Section (if image)
              if (_isImage) _buildImageThumbnail(),

              // Download Progress Overlay
              if (_isDownloading) _buildDownloadProgress(),

              // Content Section
              Padding(
                padding: AppSpacing.paddingMD,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // File Type Icon (for non-images)
                        if (!_isImage) ...[
                          _buildFileIcon(),
                          AppSpacing.horizontalSpaceSM,
                        ],

                        // Title and Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.material.title,
                                style: AppTextStyles.b1Bold,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              AppSpacing.verticalSpaceXS,
                              Row(
                                children: [
                                  // File Type Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getFileTypeColor().withOpacity(0.1),
                                      borderRadius: AppBorders.borderRadiusXS,
                                    ),
                                    child: Text(
                                      _getFileExtension().toUpperCase(),
                                      style: AppTextStyles.s2Regular.copyWith(
                                        color: _getFileTypeColor(),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  AppSpacing.horizontalSpaceXS,
                                  Text(
                                    SupabaseStorageService.getFileSizeString(
                                        widget.material.fileSize),
                                    style: AppTextStyles.s1Regular.text4,
                                  ),
                                  if (_downloadedFilePath != null) ...[
                                    AppSpacing.horizontalSpaceXS,
                                    Icon(
                                      Icons.check_circle,
                                      size: 14,
                                      color: AppColors.positive,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),

                        // More Options Button
                        PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert,
                            color: AppColors.text3,
                            size: 20,
                          ),
                          color: AppColors.base2,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppBorders.borderRadiusSM,
                          ),
                          onSelected: (value) {
                            if (value == 'copy') {
                              _copyLink(context);
                            } else if (value == 'delete' && widget.onDelete != null) {
                              widget.onDelete!();
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'copy',
                              child: Row(
                                children: [
                                  Icon(Icons.link, size: 18, color: AppColors.text2),
                                  AppSpacing.horizontalSpaceXS,
                                  Text('Copy Link', style: AppTextStyles.b2Regular),
                                ],
                              ),
                            ),
                            if (widget.canDelete)
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline,
                                        size: 18, color: AppColors.negative),
                                    AppSpacing.horizontalSpaceXS,
                                    Text(
                                      'Delete',
                                      style: AppTextStyles.b2Regular.copyWith(
                                        color: AppColors.negative,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    // Description (if available)
                    if (widget.material.description != null &&
                        widget.material.description!.isNotEmpty) ...[
                      AppSpacing.verticalSpaceSM,
                      Text(
                        widget.material.description!,
                        style: AppTextStyles.s1Regular.text3,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    AppSpacing.verticalSpaceSM,

                    // Footer Row
                    Row(
                      children: [
                        // Uploader
                        Icon(Icons.person, size: 12, color: AppColors.text4),
                        AppSpacing.horizontalSpaceXS,
                        Expanded(
                          child: Text(
                            widget.material.uploaderName,
                            style: AppTextStyles.s2Regular.text4,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        AppSpacing.horizontalSpaceSM,

                        // Date
                        Icon(Icons.access_time, size: 12, color: AppColors.text4),
                        AppSpacing.horizontalSpaceXS,
                        Text(
                          _formatDate(widget.material.uploadedAt),
                          style: AppTextStyles.s2Regular.text4,
                        ),

                        AppSpacing.horizontalSpaceSM,

                        // Open indicator
                        Icon(
                          _downloadedFilePath != null
                              ? Icons.file_open
                              : Icons.download,
                          size: 16,
                          color: AppColors.primaryAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadProgress() {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surfaceBlack2,
        border: Border(
          bottom: BorderSide(color: AppColors.border1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  value: _downloadProgress,
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.primaryAccent),
                ),
              ),
              AppSpacing.horizontalSpaceSM,
              Expanded(
                child: Text(
                  'Downloading... ${(_downloadProgress * 100).toStringAsFixed(0)}%',
                  style: AppTextStyles.s1Bold.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.verticalSpaceXS,
          LinearProgressIndicator(
            value: _downloadProgress,
            backgroundColor: AppColors.surfaceWhite1,
            valueColor: AlwaysStoppedAnimation(AppColors.primaryAccent),
            minHeight: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildImageThumbnail() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite2,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(12),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            child: Image.network(
              widget.material.fileUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                        : null,
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(AppColors.primaryAccent),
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
                        size: 48,
                        color: AppColors.text4,
                      ),
                      AppSpacing.verticalSpaceXS,
                      Text(
                        'Failed to load image',
                        style: AppTextStyles.s1Regular.text4,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Overlay gradient
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.base1.withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ),

          // Image indicator
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.base1.withOpacity(0.8),
                borderRadius: AppBorders.borderRadiusXS,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.image, size: 14, color: AppColors.primaryAccent),
                  AppSpacing.horizontalSpaceXS,
                  Text(
                    'IMAGE',
                    style: AppTextStyles.s2Regular.copyWith(
                      color: AppColors.primaryAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileIcon() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _getFileTypeColor().withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusSM,
      ),
      child: Center(
        child: _isPDF
            ? Icon(Icons.picture_as_pdf, color: _getFileTypeColor(), size: 20)
            : _isVideo
            ? Icon(Icons.play_circle_outline,
            color: _getFileTypeColor(), size: 20)
            : Text(
          SupabaseStorageService.getFileIcon(widget.material.fileName),
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  Color _getFileTypeColor() {
    if (_isImage) return AppColors.positive;
    if (_isPDF) return AppColors.negative;
    if (_isVideo) return AppColors.secondaryAccent;

    final ext = _getFileExtension();
    switch (ext) {
      case 'doc':
      case 'docx':
        return const Color(0xFF2B579A);
      case 'xls':
      case 'xlsx':
        return const Color(0xFF217346);
      case 'ppt':
      case 'pptx':
        return const Color(0xFFD24726);
      case 'zip':
      case 'rar':
        return const Color(0xFFF59E0B);
      default:
        return AppColors.primaryAccent;
    }
  }

  String _getFileExtension() {
    return widget.material.fileName.split('.').last.toLowerCase();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(date);
    }
  }

  void _handleCardTap(BuildContext context) {
    if (_isImage) {
      // Show image in full screen
      _downloadAndOpenImage(context);
    } else {
      // Download and open file
      _downloadAndOpenFile(context);
    }
  }

  Future<void> _downloadAndOpenImage(BuildContext context) async {
    try {
      // Check if already downloaded
      if (_downloadedFilePath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenImageViewer(
              imageUrl: widget.material.fileUrl,
              title: widget.material.title,
              fileDownloadService: _downloadService,
              filePath: _downloadedFilePath!,
            ),
          ),
        );
        return;
      }

      // Start download
      setState(() {
        _isDownloading = true;
        _downloadProgress = 0.0;
      });

      final filePath = await _downloadService.downloadFile(
        url: widget.material.fileUrl,
        fileName: widget.material.fileName,
        onProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() {
        _isDownloading = false;
        _downloadedFilePath = filePath;
      });

      // Open file
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FullScreenImageViewer(
            imageUrl: widget.material.fileUrl,
            title: widget.material.title,
            fileDownloadService: _downloadService,
            filePath: filePath,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }

  Future<void> _downloadAndOpenFile(BuildContext context) async {
    try {
      // Check if already downloaded
      if (_downloadedFilePath != null) {
        await _downloadService.openFile(_downloadedFilePath!);
        return;
      }

      // Start download
      setState(() {
        _isDownloading = true;
        _downloadProgress = 0.0;
      });

      final filePath = await _downloadService.downloadFile(
        url: widget.material.fileUrl,
        fileName: widget.material.fileName,
        onProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() {
        _isDownloading = false;
        _downloadedFilePath = filePath;
      });

      // Open file
      await _downloadService.openFile(filePath);
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.material.fileUrl));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Link copied to clipboard'),
          backgroundColor: AppColors.positive,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}