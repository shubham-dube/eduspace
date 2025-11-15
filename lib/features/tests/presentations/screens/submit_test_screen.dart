import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domains/repositories/test_repository.dart';
import '../bloc/test_bloc.dart';

class SubmitTestScreen extends StatefulWidget {
  final String testId;
  final AppUser currentUser;

  const SubmitTestScreen({
    super.key,
    required this.testId,
    required this.currentUser,
  });

  @override
  State<SubmitTestScreen> createState() => _SubmitTestScreenState();
}

class _SubmitTestScreenState extends State<SubmitTestScreen> {
  PlatformFile? _selectedFile;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'jpg', 'jpeg', 'png'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFile = result.files.first;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: AppColors.negative,
        ),
      );
    }
  }

  void _submitTest() {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your answer sheet to submit'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }

    context.read<TestBloc>().add(
      SubmitTest(
        testId: widget.testId,
        studentId: widget.currentUser.uid,
        studentName: widget.currentUser.name,
        file: _selectedFile!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TestBloc(TestRepository()),
      child: Scaffold(
        backgroundColor: AppColors.base1,
        appBar: AppBar(
          backgroundColor: AppColors.base1,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.text1),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Submit Answer Sheet',
            style: AppTextStyles.h2Bold.text1,
          ),
        ),
        body: BlocConsumer<TestBloc, TestState>(
          listener: (context, state) {
            if (state is TestSubmitted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test submitted successfully'),
                  backgroundColor: AppColors.positive,
                ),
              );
              Navigator.pop(context);
            }
            if (state is TestError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.negative,
                ),
              );
            }
          },
          builder: (context, state) {
            final isSubmitting = state is TestSubmitting;

            return Padding(
              padding: AppSpacing.paddingLG,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: AppSpacing.paddingMD,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite1,
                      borderRadius: AppBorders.borderRadiusSM,
                      border: Border.all(color: AppColors.border1),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.secondaryAccent,
                          size: 20,
                        ),
                        AppSpacing.horizontalSpaceMD,
                        Expanded(
                          child: Text(
                            'Upload your completed answer sheet',
                            style: AppTextStyles.b2Regular.text2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.verticalSpaceXL,
                  Text(
                    'Upload Answer Sheet',
                    style: AppTextStyles.b1Bold.text2,
                  ),
                  AppSpacing.verticalSpaceSM,
                  InkWell(
                    onTap: isSubmitting ? null : _pickFile,
                    child: Container(
                      padding: AppSpacing.paddingLG,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite1,
                        borderRadius: AppBorders.borderRadiusSM,
                        border: Border.all(
                          color: AppColors.border2,
                          style: BorderStyle.solid,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.cloud_upload,
                            size: 48,
                            color: _selectedFile != null
                                ? AppColors.positive
                                : AppColors.text4,
                          ),
                          AppSpacing.verticalSpaceMD,
                          Text(
                            _selectedFile != null
                                ? 'File Selected'
                                : 'Tap to select file',
                            style: AppTextStyles.b1Regular.text2,
                          ),
                          AppSpacing.verticalSpaceXS,
                          Text(
                            'Supported: PDF, DOC, DOCX, TXT, Images',
                            style: AppTextStyles.s2Regular.text4,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_selectedFile != null) ...[
                    AppSpacing.verticalSpaceLG,
                    Container(
                      padding: AppSpacing.paddingMD,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite2,
                        borderRadius: AppBorders.borderRadiusSM,
                        border: Border.all(color: AppColors.border2),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedFile!.name,
                                  style: AppTextStyles.b1Regular.text1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                AppSpacing.verticalSpaceXS,
                                Text(
                                  '${(_selectedFile!.size / 1024).toStringAsFixed(2)} KB',
                                  style: AppTextStyles.s2Regular.text3,
                                ),
                              ],
                            ),
                          ),
                          if (!isSubmitting)
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.text3,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _selectedFile = null;
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : _submitTest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        disabledBackgroundColor: AppColors.surfaceWhite2,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorders.borderRadiusSM,
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.text3,
                        ),
                      )
                          : Text(
                        'Submit Test',
                        style: AppTextStyles.b1Bold.copyWith(
                          color: AppColors.base1,
                        ),
                      ),
                    ),
                  ),
                  AppSpacing.verticalSpaceLG,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}