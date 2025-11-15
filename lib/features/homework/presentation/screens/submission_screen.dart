import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domain/repositories/homework_repository.dart';
import '../bloc/homework_bloc.dart';
import '../widgets/submission_card.dart';

class SubmissionsScreen extends StatefulWidget {
  final String homeworkId;

  const SubmissionsScreen({
    super.key,
    required this.homeworkId,
  });

  @override
  State<SubmissionsScreen> createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {

  @override
  void initState() {
    context.read<HomeworkBloc>().add(LoadAllSubmissions(widget.homeworkId));
    super.initState();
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
          'Submissions',
          style: AppTextStyles.h2Bold.text1,
        ),
      ),
      body: BlocConsumer<HomeworkBloc, HomeworkState>(
        buildWhen: (previous, current) => current is AllSubmissionLoadError || current is AllSubmissionsLoading || current is AllSubmissionsLoaded,
        listener: (context, state) {
          if (state is AllSubmissionLoadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AllSubmissionsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is AllSubmissionsLoaded) {
            if (state.submissions.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.separated(
              padding: AppSpacing.paddingLG,
              itemCount: state.submissions.length,
              separatorBuilder: (context, index) =>
              AppSpacing.verticalSpaceMD,
              itemBuilder: (context, index) {
                final submission = state.submissions[index];
                return SubmissionCard(
                  submission: submission,
                  onTap: () {
                    _showSubmissionDetails(context, submission);
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 80,
            color: AppColors.text5,
          ),
          AppSpacing.verticalSpaceLG,
          Text(
            'No Submissions Yet',
            style: AppTextStyles.h3Bold.text2,
          ),
          AppSpacing.verticalSpaceSM,
          Text(
            'Students haven\'t submitted their homework',
            style: AppTextStyles.b2Regular.text3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showSubmissionDetails(BuildContext context, submission) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.base2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BlocProvider.value(
        value: BlocProvider.of<HomeworkBloc>(context),
        child: _SubmissionDetailsSheet(
          submission: submission,
          homeworkId: widget.homeworkId,
        ),
      ),
    );
  }
}

class _SubmissionDetailsSheet extends StatefulWidget {
  final submission;
  final String homeworkId;

  const _SubmissionDetailsSheet({
    required this.submission,
    required this.homeworkId,
  });

  @override
  State<_SubmissionDetailsSheet> createState() =>
      _SubmissionDetailsSheetState();
}

class _SubmissionDetailsSheetState extends State<_SubmissionDetailsSheet> {
  final _feedbackController = TextEditingController();
  final _scoreController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _feedbackController.text = widget.submission.feedback ?? '';
    _scoreController.text = widget.submission.score?.toString() ?? '';
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  void _updateSubmission() {
    final score = int.tryParse(_scoreController.text);
    if (score != null && (score < 0 || score > 100)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Score must be between 0 and 100'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }

    context.read<HomeworkBloc>().add(
      UpdateSubmission(
        homeworkId: widget.homeworkId,
        studentId: widget.submission.studentId,
        feedback: _feedbackController.text.trim().isEmpty
            ? null
            : _feedbackController.text.trim(),
        score: score,
      ),
    );
  }

  Future<void> _openFile(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeworkBloc, HomeworkState>(
      listener: (context, state) {
        if (state is SubmissionUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Submission updated successfully'),
              backgroundColor: AppColors.positive,
            ),
          );
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final isUpdating = state is SubmissionUpdating;

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.submission.studentName,
                        style: AppTextStyles.h3Bold.text1,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.text3),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                AppSpacing.verticalSpaceSM,
                Text(
                  'Submitted: ${DateFormat('MMM dd, yyyy - hh:mm a').format(widget.submission.submittedAt)}',
                  style: AppTextStyles.b2Regular.text3,
                ),
                AppSpacing.verticalSpaceLG,
                InkWell(
                  onTap: () => _openFile(widget.submission.fileUrl),
                  child: Container(
                    padding: AppSpacing.paddingMD,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite1,
                      borderRadius: AppBorders.borderRadiusSM,
                      border: Border.all(color: AppColors.border1),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.insert_drive_file,
                          color: AppColors.primaryAccent,
                          size: 24,
                        ),
                        AppSpacing.horizontalSpaceMD,
                        Expanded(
                          child: Text(
                            widget.submission.fileName,
                            style: AppTextStyles.b1Regular.text1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.download,
                          color: AppColors.text3,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.verticalSpaceLG,
                Text(
                  'Feedback',
                  style: AppTextStyles.b1Bold.text2,
                ),
                AppSpacing.verticalSpaceSM,
                TextField(
                  controller: _feedbackController,
                  style: AppTextStyles.b1Regular.text1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter feedback (optional)',
                    hintStyle: AppTextStyles.b1Regular.text4,
                    filled: true,
                    fillColor: AppColors.surfaceWhite1,
                    border: OutlineInputBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                      borderSide: const BorderSide(color: AppColors.border1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                      borderSide: const BorderSide(color: AppColors.border1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                      borderSide:
                      const BorderSide(color: AppColors.primaryAccent),
                    ),
                    contentPadding: AppSpacing.paddingMD,
                  ),
                ),
                AppSpacing.verticalSpaceLG,
                Text(
                  'Score (out of 100)',
                  style: AppTextStyles.b1Bold.text2,
                ),
                AppSpacing.verticalSpaceSM,
                TextField(
                  controller: _scoreController,
                  style: AppTextStyles.b1Regular.text1,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter score (optional)',
                    hintStyle: AppTextStyles.b1Regular.text4,
                    filled: true,
                    fillColor: AppColors.surfaceWhite1,
                    border: OutlineInputBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                      borderSide: const BorderSide(color: AppColors.border1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                      borderSide: const BorderSide(color: AppColors.border1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                      borderSide:
                      const BorderSide(color: AppColors.primaryAccent),
                    ),
                    contentPadding: AppSpacing.paddingMD,
                  ),
                ),
                AppSpacing.verticalSpaceXL,
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isUpdating ? null : _updateSubmission,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      disabledBackgroundColor: AppColors.surfaceWhite2,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorders.borderRadiusSM,
                      ),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.text3,
                      ),
                    )
                        : Text(
                      'Update',
                      style: AppTextStyles.b1Bold.copyWith(
                        color: AppColors.base1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}