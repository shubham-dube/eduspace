import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domains/models/test_model.dart';
import '../../domains/repositories/test_repository.dart';
import '../bloc/test_bloc.dart';
import '../widgets/test_submission_card.dart';

class TestSubmissionsScreen extends StatefulWidget {
  final String testId;

  const TestSubmissionsScreen({
    super.key,
    required this.testId,
  });

  @override
  State<TestSubmissionsScreen> createState() => _TestSubmissionsScreenState();
}

class _TestSubmissionsScreenState extends State<TestSubmissionsScreen> {

  @override
  void initState() {
    context.read<TestBloc>()
      ..add(LoadAllSubmissions(widget.testId))
      ..add(LoadTestDetails(widget.testId));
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
          'Test Submissions',
          style: AppTextStyles.h2Bold.text1,
        ),
      ),
      body: BlocConsumer<TestBloc, TestState>(
        buildWhen: (prev, curr) => curr is TestSubmissionLoadError || curr is TestSubmissionsLoading || curr is AllSubmissionsLoaded,
        listener: (context, state) {
          if (state is TestSubmissionLoadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TestSubmissionsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is AllSubmissionsLoaded) {
            return Column(
              children: [
                _buildStatisticsHeader(context),
                Expanded(
                  child: state.submissions.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                    padding: AppSpacing.paddingLG,
                    itemCount: state.submissions.length,
                    separatorBuilder: (context, index) =>
                    AppSpacing.verticalSpaceMD,
                    itemBuilder: (context, index) {
                      final submission = state.submissions[index];
                      return TestSubmissionCard(
                        submission: submission,
                        onTap: () {
                          _showSubmissionDetails(context, submission);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatisticsHeader(BuildContext context) {
    return BlocBuilder<TestBloc, TestState>(
      builder: (context, state) {
        if (state is TestDetailsLoaded) {
          final test = state.test;
          final submissions = state.allSubmissions;
          final gradedCount =
              submissions.where((s) => s.score != null).length;

          double avgScore = 0;
          if (gradedCount > 0) {
            final scores = submissions
                .where((s) => s.score != null)
                .map((s) => s.score!)
                .toList();
            avgScore = scores.reduce((a, b) => a + b) / scores.length;
          }

          return Container(
            margin: AppSpacing.paddingLG,
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: AppBorders.borderRadiusMD,
              border: Border.all(color: AppColors.border1),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Total',
                        '${submissions.length}',
                        Icons.people,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Graded',
                        '$gradedCount',
                        Icons.grade,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Average',
                        avgScore > 0 ? avgScore.toStringAsFixed(1) : '-',
                        Icons.analytics,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryAccent, size: 20),
        AppSpacing.verticalSpaceXS,
        Text(
          value,
          style: AppTextStyles.h3Bold.text1,
        ),
        AppSpacing.verticalSpaceXS,
        Text(
          label,
          style: AppTextStyles.s2Regular.text3,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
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
            'Students haven\'t submitted their answers',
            style: AppTextStyles.b2Regular.text3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showSubmissionDetails(BuildContext context, TestSubmission submission) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.base2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BlocProvider.value(
        value: BlocProvider.of<TestBloc>(context),
        child: _SubmissionDetailsSheet(
          submission: submission,
          testId: widget.testId,
        ),
      ),
    );
  }
}

class _SubmissionDetailsSheet extends StatefulWidget {
  final TestSubmission submission;
  final String testId;

  const _SubmissionDetailsSheet({
    required this.submission,
    required this.testId,
  });

  @override
  State<_SubmissionDetailsSheet> createState() =>
      _SubmissionDetailsSheetState();
}

class _SubmissionDetailsSheetState extends State<_SubmissionDetailsSheet> {
  final _feedbackController = TextEditingController();
  final _scoreController = TextEditingController();
  int? _totalMarks;

  @override
  void initState() {
    super.initState();
    _feedbackController.text = widget.submission.feedback ?? '';
    _scoreController.text = widget.submission.score?.toString() ?? '';
    _loadTestDetails();
  }

  Future<void> _loadTestDetails() async {
    final testBloc = context.read<TestBloc>();
    testBloc.add(LoadTestDetails(widget.testId));
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  void _updateSubmission() {
    final score = int.tryParse(_scoreController.text);

    if (score != null && _totalMarks != null && (score < 0 || score > _totalMarks!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Score must be between 0 and $_totalMarks'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }

    String? grade;
    if (score != null && _totalMarks != null) {
      grade = TestSubmission.calculateGrade(score, _totalMarks!);
    }

    context.read<TestBloc>().add(
      UpdateSubmission(
        testId: widget.testId,
        studentId: widget.submission.studentId,
        score: score,
        feedback: _feedbackController.text.trim().isEmpty
            ? null
            : _feedbackController.text.trim(),
        grade: grade,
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
    return BlocConsumer<TestBloc, TestState>(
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
        if (state is TestDetailsLoaded) {
          setState(() {
            _totalMarks = state.test.totalMarks;
          });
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
                  'Score ${_totalMarks != null ? "(out of $_totalMarks)" : ""}',
                  style: AppTextStyles.b1Bold.text2,
                ),
                AppSpacing.verticalSpaceSM,
                TextField(
                  controller: _scoreController,
                  style: AppTextStyles.b1Regular.text1,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter score',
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