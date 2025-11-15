import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domains/repositories/test_repository.dart';
import '../bloc/test_bloc.dart';

class CreateTestScreen extends StatefulWidget {
  final String batchId;
  final AppUser currentUser;

  const CreateTestScreen({
    super.key,
    required this.batchId,
    required this.currentUser,
  });

  @override
  State<CreateTestScreen> createState() => _CreateTestScreenState();
}

class _CreateTestScreenState extends State<CreateTestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _totalMarksController = TextEditingController(text: '100');
  final _durationController = TextEditingController(text: '60');

  String _selectedType = 'quiz';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  PlatformFile? _selectedFile;

  final List<Map<String, String>> _testTypes = [
    {'value': 'quiz', 'label': 'Quiz'},
    {'value': 'midterm', 'label': 'Mid-term'},
    {'value': 'final', 'label': 'Final Exam'},
    {'value': 'practice', 'label': 'Practice Test'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _totalMarksController.dispose();
    _durationController.dispose();
    super.dispose();
  }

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

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryAccent,
              surface: AppColors.base2,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _createTest() {
    if (_formKey.currentState!.validate()) {
      final totalMarks = int.tryParse(_totalMarksController.text);
      final duration = int.tryParse(_durationController.text);

      if (totalMarks == null || totalMarks <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid total marks'),
            backgroundColor: AppColors.negative,
          ),
        );
        return;
      }

      if (duration == null || duration <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid duration'),
            backgroundColor: AppColors.negative,
          ),
        );
        return;
      }

      context.read<TestBloc>().add(
        CreateTest(
          batchId: widget.batchId,
          title: _titleController.text.trim(),
          type: _selectedType,
          description: _descriptionController.text.trim(),
          scheduledDate: _selectedDate,
          totalMarks: totalMarks,
          duration: duration,
          createdBy: widget.currentUser.uid,
          creatorName: widget.currentUser.name,
          questionPaper: _selectedFile,
        ),
      );
    }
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
            'Create Test',
            style: AppTextStyles.h2Bold.text1,
          ),
        ),
        body: BlocConsumer<TestBloc, TestState>(
          listener: (context, state) {
            if (state is TestCreated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test created successfully'),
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
            final isCreating = state is TestCreating;

            return SingleChildScrollView(
              padding: AppSpacing.paddingLG,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(
                      controller: _titleController,
                      label: 'Title',
                      hint: 'Enter test title',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    AppSpacing.verticalSpaceLG,
                    _buildTypeSelector(),
                    AppSpacing.verticalSpaceLG,
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Description',
                      hint: 'Enter test description',
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    AppSpacing.verticalSpaceLG,
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _totalMarksController,
                            label: 'Total Marks',
                            hint: '100',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        AppSpacing.horizontalSpaceMD,
                        Expanded(
                          child: _buildTextField(
                            controller: _durationController,
                            label: 'Duration (min)',
                            hint: '60',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.verticalSpaceLG,
                    _buildDatePicker(),
                    AppSpacing.verticalSpaceLG,
                    _buildFilePickerButton(),
                    if (_selectedFile != null) ...[
                      AppSpacing.verticalSpaceMD,
                      _buildSelectedFile(),
                    ],
                    AppSpacing.verticalSpaceXXL,
                    _buildCreateButton(isCreating),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.b1Bold.text2,
        ),
        AppSpacing.verticalSpaceSM,
        TextFormField(
          controller: controller,
          style: AppTextStyles.b1Regular.text1,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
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
              borderSide: const BorderSide(color: AppColors.primaryAccent),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppBorders.borderRadiusSM,
              borderSide: const BorderSide(color: AppColors.negative),
            ),
            contentPadding: AppSpacing.paddingMD,
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Test Type',
          style: AppTextStyles.b1Bold.text2,
        ),
        AppSpacing.verticalSpaceSM,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _testTypes.map((type) {
            final isSelected = _selectedType == type['value'];
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedType = type['value']!;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryAccent.withOpacity(0.1)
                      : AppColors.surfaceWhite1,
                  borderRadius: AppBorders.borderRadiusSM,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryAccent
                        : AppColors.border1,
                  ),
                ),
                child: Text(
                  type['label']!,
                  style: AppTextStyles.b2Regular.copyWith(
                    color: isSelected ? AppColors.primaryAccent : AppColors.text2,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scheduled Date',
          style: AppTextStyles.b1Bold.text2,
        ),
        AppSpacing.verticalSpaceSM,
        InkWell(
          onTap: _selectDate,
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
                  Icons.calendar_today,
                  color: AppColors.primaryAccent,
                  size: 20,
                ),
                AppSpacing.horizontalSpaceMD,
                Text(
                  DateFormat('MMM dd, yyyy').format(_selectedDate),
                  style: AppTextStyles.b1Regular.text1,
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.text3,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilePickerButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question Paper (Optional)',
          style: AppTextStyles.b1Bold.text2,
        ),
        AppSpacing.verticalSpaceSM,
        InkWell(
          onTap: _pickFile,
          child: Container(
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: AppBorders.borderRadiusSM,
              border: Border.all(
                color: AppColors.border1,
                style: BorderStyle.solid,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.attach_file,
                  color: AppColors.primaryAccent,
                  size: 20,
                ),
                AppSpacing.horizontalSpaceSM,
                Text(
                  'Attach Question Paper',
                  style: AppTextStyles.b1Regular.text2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedFile() {
    return Container(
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
            size: 20,
          ),
          AppSpacing.horizontalSpaceMD,
          Expanded(
            child: Text(
              _selectedFile!.name,
              style: AppTextStyles.b2Regular.text2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.text3, size: 20),
            onPressed: () {
              setState(() {
                _selectedFile = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton(bool isCreating) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isCreating ? null : _createTest,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryAccent,
          disabledBackgroundColor: AppColors.surfaceWhite2,
          shape: RoundedRectangleBorder(
            borderRadius: AppBorders.borderRadiusSM,
          ),
        ),
        child: isCreating
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.text3,
          ),
        )
            : Text(
          'Create Test',
          style: AppTextStyles.b1Bold.copyWith(color: AppColors.base1),
        ),
      ),
    );
  }
}