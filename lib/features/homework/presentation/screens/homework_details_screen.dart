import 'package:eduspace/features/homework/presentation/screens/submission_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/network/file_download_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../../core/widgets/full_screen_image_viewer.dart';
import '../../../auth/domain/models/app_user.dart';
import '../bloc/homework_bloc.dart';
import 'submit_homework_screen.dart';

class HomeworkDetailsScreen extends StatefulWidget {
  final String homeworkId;
  final AppUser currentUser;
  final bool isTeacher;

  const HomeworkDetailsScreen({
    super.key,
    required this.homeworkId,
    required this.currentUser,
    required this.isTeacher
  });

  @override
  State<HomeworkDetailsScreen> createState() => _HomeworkDetailsScreenState();
}

class _HomeworkDetailsScreenState extends State<HomeworkDetailsScreen> {
  final FileDownloadService _downloadService = FileDownloadService();
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _downloadedFilePath;

  @override
  void initState() {
    context.read<HomeworkBloc>()
      ..add(LoadHomeworkDetails(widget.homeworkId))
      ..add(LoadSubmission(
        homeworkId: widget.homeworkId,
        studentId: widget.currentUser.uid,
      ))
      ..add(LoadAllSubmissions(widget.homeworkId));
    super.initState();
  }

  bool _isImage(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(ext);
  }

  Future<void> _checkFileExists(String fileName) async {
    final filePath = await _downloadService.getFilePath(fileName);
    if (mounted) {
      setState(() {
        _downloadedFilePath = filePath;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.base1,
      appBar: AppBar(
        backgroundColor: AppColors.base1,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Homework Details',
          style: AppTextStyles.h2Bold.text1,
        ),
        actions: [
          if (widget.isTeacher)
            IconButton(
              icon: const Icon(Icons.people, color: AppColors.primaryAccent),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SubmissionsScreen(
                      homeworkId: widget.homeworkId,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: BlocConsumer<HomeworkBloc, HomeworkState>(
        buildWhen: (previous, current) => current is HomeworkDetailsLoadError || current is HomeworkDetailsLoading || current is HomeworkDetailsLoaded,
        listener: (context, state) {
          if (state is HomeworkDetailsLoadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
          if (state is HomeworkDetailsLoaded && state.homework.fileUrl != null) {
            _checkFileExists(state.homework.fileName!);
          }
        },
        builder: (context, state) {
          if (state is HomeworkDetailsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is HomeworkDetailsLoaded) {
            final homework = state.homework;
            final hasSubmitted = state.userSubmission != null;

            return SingleChildScrollView(
              padding: AppSpacing.paddingLG,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(homework),
                  AppSpacing.verticalSpaceLG,
                  Text(
                    homework.title,
                    style: AppTextStyles.h2Bold.text1,
                  ),
                  AppSpacing.verticalSpaceSM,
                  _buildInfoRow(
                    Icons.person,
                    'Created by ${homework.creatorName}',
                  ),
                  AppSpacing.verticalSpaceXS,
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Due: ${DateFormat('MMM dd, yyyy').format(homework.dueDate)}',
                  ),
                  AppSpacing.verticalSpaceLG,
                  _buildSectionTitle('Description'),
                  AppSpacing.verticalSpaceSM,
                  Text(
                    homework.description,
                    style: AppTextStyles.b1Regular.text2,
                  ),
                  if (homework.fileUrl != null) ...[
                    AppSpacing.verticalSpaceLG,
                    _buildSectionTitle('Attachment'),
                    AppSpacing.verticalSpaceSM,
                    if (_isDownloading)
                      _buildDownloadProgress()
                    else
                      _buildAttachment(homework.fileName!, homework.fileUrl!),
                  ],
                  AppSpacing.verticalSpaceXXL,
                  if (!widget.isTeacher) ...[
                    if (hasSubmitted)
                      _buildSubmittedStatus(state.userSubmission!)
                    else
                      _buildSubmitButton(context, homework),
                  ],
                  if (widget.isTeacher) ...[
                    _buildSubmissionsButton(
                      context,
                      state.allSubmissions.length,
                    ),
                  ],
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDownloadProgress() {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusSM,
        border: Border.all(color: AppColors.border1),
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
                  style: AppTextStyles.b1Regular.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.verticalSpaceXS,
          LinearProgressIndicator(
            value: _downloadProgress,
            backgroundColor: AppColors.surfaceWhite2,
            valueColor: AlwaysStoppedAnimation(AppColors.primaryAccent),
            minHeight: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(homework) {
    final isOverdue = homework.isOverdue;
    final isDueToday = homework.isDueToday;

    Color badgeColor;
    String badgeText;
    IconData badgeIcon;

    if (isOverdue) {
      badgeColor = AppColors.negative;
      badgeText = 'Overdue';
      badgeIcon = Icons.warning;
    } else if (isDueToday) {
      badgeColor = AppColors.secondaryAccent;
      badgeText = 'Due Today';
      badgeIcon = Icons.today;
    } else {
      badgeColor = AppColors.positive;
      badgeText = '${homework.daysRemaining} days left';
      badgeIcon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusXS,
        border: Border.all(color: badgeColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badgeIcon, color: badgeColor, size: 16),
          AppSpacing.horizontalSpaceXS,
          Text(
            badgeText,
            style: AppTextStyles.s1Bold.copyWith(color: badgeColor),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.text3, size: 16),
        AppSpacing.horizontalSpaceXS,
        Text(
          text,
          style: AppTextStyles.b2Regular.text3,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.b1Bold.text2,
    );
  }

  Widget _buildAttachment(String fileName, String fileUrl) {
    final isImage = _isImage(fileName);

    return InkWell(
      onTap: _isDownloading ? null : () => _handleFileTap(fileName, fileUrl),
      child: Container(
        padding: AppSpacing.paddingMD,
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite1,
          borderRadius: AppBorders.borderRadiusSM,
          border: Border.all(color: AppColors.border1),
        ),
        child: Row(
          children: [
            Icon(
              isImage ? Icons.image : Icons.insert_drive_file,
              color: AppColors.primaryAccent,
              size: 24,
            ),
            AppSpacing.horizontalSpaceMD,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: AppTextStyles.b1Regular.text1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_downloadedFilePath != null) ...[
                    AppSpacing.verticalSpaceXS,
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 12,
                          color: AppColors.positive,
                        ),
                        AppSpacing.horizontalSpaceXS,
                        Text(
                          'Downloaded',
                          style: AppTextStyles.s2Regular.copyWith(
                            color: AppColors.positive,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              _downloadedFilePath != null
                  ? (isImage ? Icons.visibility : Icons.file_open)
                  : Icons.download,
              color: AppColors.primaryAccent,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleFileTap(String fileName, String fileUrl) async {
    final isImage = _isImage(fileName);

    if (isImage) {
      await _downloadAndOpenImage(fileName, fileUrl);
    } else {
      await _downloadAndOpenFile(fileName, fileUrl);
    }
  }

  Future<void> _downloadAndOpenImage(String fileName, String fileUrl) async {
    try {
      // Check if already downloaded
      if (_downloadedFilePath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenImageViewer(
              imageUrl: fileUrl,
              title: fileName,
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
        url: fileUrl,
        fileName: fileName,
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

      // Open image viewer
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenImageViewer(
              imageUrl: fileUrl,
              title: fileName,
              fileDownloadService: _downloadService,
              filePath: filePath,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }

  Future<void> _downloadAndOpenFile(String fileName, String fileUrl) async {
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
        url: fileUrl,
        fileName: fileName,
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

      // Open file with external app
      await _downloadService.openFile(filePath);
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });


      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }

  Widget _buildSubmittedStatus(submission) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.positive.withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusSM,
        border: Border.all(color: AppColors.positive.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.positive),
              AppSpacing.horizontalSpaceSM,
              Text(
                'Submitted',
                style: AppTextStyles.b1Bold.copyWith(color: AppColors.positive),
              ),
            ],
          ),
          AppSpacing.verticalSpaceSM,
          Text(
            'Submitted on: ${DateFormat('MMM dd, yyyy - hh:mm a').format(submission.submittedAt)}',
            style: AppTextStyles.b2Regular.text3,
          ),
          if (submission.feedback != null) ...[
            AppSpacing.verticalSpaceMD,
            Text(
              'Feedback:',
              style: AppTextStyles.b1Bold.text2,
            ),
            AppSpacing.verticalSpaceXS,
            Text(
              submission.feedback!,
              style: AppTextStyles.b2Regular.text2,
            ),
          ],
          if (submission.score != null) ...[
            AppSpacing.verticalSpaceMD,
            Text(
              'Score: ${submission.score}/100',
              style: AppTextStyles.b1Bold.copyWith(color: AppColors.primaryAccent),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, homework) {
    final isOverdue = homework.isOverdue;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isOverdue
            ? null
            : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SubmitHomeworkScreen(
                homeworkId: widget.homeworkId,
                currentUser: widget.currentUser,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryAccent,
          disabledBackgroundColor: AppColors.surfaceWhite2,
          shape: RoundedRectangleBorder(
            borderRadius: AppBorders.borderRadiusSM,
          ),
        ),
        child: Text(
          isOverdue ? 'Submission Closed' : 'Submit Homework',
          style: AppTextStyles.b1Bold.copyWith(
            color: isOverdue ? AppColors.text4 : AppColors.base1,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmissionsButton(BuildContext context, int count) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SubmissionsScreen(
                homeworkId: widget.homeworkId,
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
          'View Submissions ($count)',
          style: AppTextStyles.b1Bold.copyWith(color: AppColors.base1),
        ),
      ),
    );
  }

}