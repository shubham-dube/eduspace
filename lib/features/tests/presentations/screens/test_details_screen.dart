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
import '../../domains/repositories/test_repository.dart';
import '../bloc/test_bloc.dart';
import 'submit_test_screen.dart';
import 'test_submissions_screen.dart';

class TestDetailsScreen extends StatefulWidget {
  final String testId;
  final AppUser currentUser;
  final bool isTeacher;

  const TestDetailsScreen({
    super.key,
    required this.testId,
    required this.currentUser,
    required this.isTeacher
  });

  @override
  State<TestDetailsScreen> createState() => _TestDetailsScreenState();
}

class _TestDetailsScreenState extends State<TestDetailsScreen> {
  final FileDownloadService _downloadService = FileDownloadService();
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _downloadedFilePath;

  @override
  void initState() {
    context.read<TestBloc>()
      ..add(LoadTestDetails(widget.testId))
      ..add(LoadSubmission(
        testId: widget.testId,
        studentId: widget.currentUser.uid,
      ));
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
          'Test Details',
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
                    builder: (context) => TestSubmissionsScreen(
                      testId: widget.testId,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: BlocConsumer<TestBloc, TestState>(
        buildWhen: (prev, curr) => curr is TestDetailsLoaded || curr is TestDetailsLoadError || curr is TestDetailsLoading,
        listener: (context, state) {
          if (state is TestDetailsLoadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
          if (state is TestDetailsLoaded && state.test.fileUrl != null) {
            _checkFileExists(state.test.fileName!);
          }
        },
        builder: (context, state) {
          if (state is TestDetailsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is TestDetailsLoaded) {
            final test = state.test;
            final hasSubmitted = state.userSubmission != null;

            return SingleChildScrollView(
              padding: AppSpacing.paddingLG,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(test),
                  AppSpacing.verticalSpaceSM,
                  _buildTypeBadge(test),
                  AppSpacing.verticalSpaceLG,
                  Text(
                    test.title,
                    style: AppTextStyles.h2Bold.text1,
                  ),
                  AppSpacing.verticalSpaceSM,
                  _buildInfoRow(
                    Icons.person,
                    'Created by ${test.creatorName}',
                  ),
                  AppSpacing.verticalSpaceXS,
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Scheduled: ${DateFormat('MMM dd, yyyy').format(test.scheduledDate)}',
                  ),
                  AppSpacing.verticalSpaceXS,
                  _buildInfoRow(
                    Icons.timer,
                    'Duration: ${test.duration} minutes',
                  ),
                  AppSpacing.verticalSpaceXS,
                  _buildInfoRow(
                    Icons.grade,
                    'Total Marks: ${test.totalMarks}',
                  ),
                  AppSpacing.verticalSpaceLG,
                  _buildSectionTitle('Description'),
                  AppSpacing.verticalSpaceSM,
                  Text(
                    test.description,
                    style: AppTextStyles.b1Regular.text2,
                  ),
                  if (test.fileUrl != null) ...[
                    AppSpacing.verticalSpaceLG,
                    _buildSectionTitle('Question Paper'),
                    AppSpacing.verticalSpaceSM,
                    if (_isDownloading)
                      _buildDownloadProgress()
                    else
                      _buildAttachment(test.fileName!, test.fileUrl!),
                  ],
                  AppSpacing.verticalSpaceXXL,
                  if (!widget.isTeacher) ...[
                    if (hasSubmitted)
                      _buildSubmittedStatus(state.userSubmission!)
                    else
                      _buildSubmitButton(context, test),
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

  Widget _buildStatusBadge(test) {
    final isUpcoming = test.isUpcoming;
    final isToday = test.isToday;

    Color badgeColor;
    String badgeText;
    IconData badgeIcon;

    if (isToday) {
      badgeColor = AppColors.negative;
      badgeText = 'Today';
      badgeIcon = Icons.today;
    } else if (isUpcoming) {
      badgeColor = AppColors.positive;
      badgeText = '${test.daysUntil} days left';
      badgeIcon = Icons.schedule;
    } else {
      badgeColor = AppColors.text3;
      badgeText = 'Completed';
      badgeIcon = Icons.check_circle;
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

  Widget _buildTypeBadge(test) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondaryAccent.withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusXS,
        border: Border.all(color: AppColors.secondaryAccent.withOpacity(0.3)),
      ),
      child: Text(
        test.typeDisplayName,
        style: AppTextStyles.s1Bold.copyWith(color: AppColors.secondaryAccent),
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
          if (submission.score != null) ...[
            AppSpacing.verticalSpaceMD,
            Row(
              children: [
                Text(
                  'Score: ${submission.score}',
                  style: AppTextStyles.b1Bold.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
                if (submission.grade != null) ...[
                  AppSpacing.horizontalSpaceSM,
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryAccent.withOpacity(0.1),
                      borderRadius: AppBorders.borderRadiusXS,
                    ),
                    child: Text(
                      submission.grade!,
                      style: AppTextStyles.s1Bold.copyWith(
                        color: AppColors.secondaryAccent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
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
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, test) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SubmitTestScreen(
                testId: widget.testId,
                currentUser: widget.currentUser,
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
          'Submit Answer Sheet',
          style: AppTextStyles.b1Bold.copyWith(color: AppColors.base1),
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
              builder: (context) => TestSubmissionsScreen(
                testId: widget.testId,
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