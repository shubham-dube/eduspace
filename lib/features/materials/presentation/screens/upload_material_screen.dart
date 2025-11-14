// lib/features/materials/presentation/screens/upload_material_screen.dart

import 'dart:io';
import 'package:flutter/material.dart' hide MaterialState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/repositories/material_repository.dart';
import '../../domain/services/supabase_storage_service.dart';
import '../bloc/material_bloc.dart';
import '../bloc/material_event.dart';
import '../bloc/material_state.dart';

class UploadMaterialScreen extends StatefulWidget {
  final String batchId;

  const UploadMaterialScreen({
    super.key,
    required this.batchId,
  });

  @override
  State<UploadMaterialScreen> createState() => _UploadMaterialScreenState();
}

class _UploadMaterialScreenState extends State<UploadMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  File? _selectedFile;
  String? _fileName;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        setState(() {
          _selectedFile = File(file.path!);
          _fileName = file.name;

          // Auto-fill title if empty
          if (_titleController.text.isEmpty) {
            _titleController.text = file.name.split('.').first;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: AppColors.negative,
          ),
        );
      }
    }
  }

  void _handleUpload(BuildContext context, String userId, String userName) {
    if (_formKey.currentState!.validate() && _selectedFile != null) {
      context.read<MaterialBloc>().add(
        UploadMaterial(
          batchId: widget.batchId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          file: _selectedFile!,
          fileName: _fileName!,
          uploadedBy: userId,
          uploaderName: userName,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MaterialBloc(
        materialRepository: MaterialRepository(),
      ),
      child: BlocConsumer<MaterialBloc, MaterialState>(
        listener: (context, state) {
          if (state is MaterialUploadSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Material uploaded successfully',
                  style: AppTextStyles.b2Regular,
                ),
                backgroundColor: AppColors.positive,
              ),
            );
            Navigator.pop(context, true);
          } else if (state is MaterialError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, materialState) {
          final isUploading = materialState is MaterialUploading;
          final uploadProgress = materialState is MaterialUploading
              ? materialState.progress
              : 0.0;

          return Scaffold(
            backgroundColor: AppColors.base1,
            appBar: AppBar(
              backgroundColor: AppColors.base1,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.close, color: AppColors.text1),
                onPressed: isUploading ? null : () => Navigator.pop(context),
              ),
              title: Text('Upload Material', style: AppTextStyles.h3Bold),
            ),
            body: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }

                final user = authState.user;

                return SingleChildScrollView(
                  padding: AppSpacing.paddingLG,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // File Picker
                        InkWell(
                          onTap: isUploading ? null : _pickFile,
                          borderRadius: AppBorders.borderRadiusMD,
                          child: Container(
                            padding: AppSpacing.paddingXL,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite1,
                              borderRadius: AppBorders.borderRadiusMD,
                              border: Border.all(
                                color: _selectedFile != null
                                    ? AppColors.primaryAccent
                                    : AppColors.border2,
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  _selectedFile != null
                                      ? Icons.check_circle
                                      : Icons.cloud_upload,
                                  size: 64,
                                  color: _selectedFile != null
                                      ? AppColors.primaryAccent
                                      : AppColors.text3,
                                ),
                                AppSpacing.verticalSpaceMD,
                                Text(
                                  _selectedFile != null
                                      ? _fileName ?? 'File selected'
                                      : 'Tap to select file',
                                  style: AppTextStyles.b1Bold.copyWith(
                                    color: _selectedFile != null
                                        ? AppColors.primaryAccent
                                        : AppColors.text2,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_selectedFile != null) ...[
                                  AppSpacing.verticalSpaceXS,
                                  FutureBuilder<int>(
                                    future: _selectedFile!.length(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) return const SizedBox();
                                      return Text(
                                        SupabaseStorageService.getFileSizeString(
                                            snapshot.data!),
                                        style: AppTextStyles.b2Regular.text4,
                                      );
                                    },
                                  ),
                                ],
                                if (_selectedFile == null) ...[
                                  AppSpacing.verticalSpaceXS,
                                  Text(
                                    'PDF, DOC, PPT, Images, Videos, etc.',
                                    style: AppTextStyles.b2Regular.text4,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        AppSpacing.verticalSpaceXL,

                        // Title Field
                        Text('Title', style: AppTextStyles.b1Bold),
                        AppSpacing.verticalSpaceXS,
                        TextFormField(
                          controller: _titleController,
                          enabled: !isUploading,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title';
                            }
                            return null;
                          },
                          style: AppTextStyles.b1Regular,
                          decoration: InputDecoration(
                            hintText: 'e.g., Chapter 5 Notes',
                            hintStyle: AppTextStyles.b1Regular.text4,
                            filled: true,
                            fillColor: AppColors.surfaceWhite1,
                            border: OutlineInputBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                              borderSide: BorderSide(color: AppColors.border1),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                              borderSide: BorderSide(color: AppColors.border1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                              borderSide: BorderSide(
                                color: AppColors.primaryAccent,
                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        AppSpacing.verticalSpaceLG,

                        // Description Field (Optional)
                        Text('Description (Optional)', style: AppTextStyles.b1Bold),
                        AppSpacing.verticalSpaceXS,
                        TextFormField(
                          controller: _descriptionController,
                          enabled: !isUploading,
                          maxLines: 3,
                          style: AppTextStyles.b1Regular,
                          decoration: InputDecoration(
                            hintText: 'Add a description...',
                            hintStyle: AppTextStyles.b1Regular.text4,
                            filled: true,
                            fillColor: AppColors.surfaceWhite1,
                            border: OutlineInputBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                              borderSide: BorderSide(color: AppColors.border1),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                              borderSide: BorderSide(color: AppColors.border1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                              borderSide: BorderSide(
                                color: AppColors.primaryAccent,
                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        AppSpacing.verticalSpaceXXL,

                        // Upload Progress
                        if (isUploading) ...[
                          Column(
                            children: [
                              LinearProgressIndicator(
                                value: uploadProgress,
                                backgroundColor: AppColors.surfaceWhite1,
                                valueColor: AlwaysStoppedAnimation(
                                  AppColors.primaryAccent,
                                ),
                                minHeight: 8,
                                borderRadius: AppBorders.borderRadiusXS,
                              ),
                              AppSpacing.verticalSpaceMD,
                              Text(
                                'Uploading... ${(uploadProgress * 100).toInt()}%',
                                style: AppTextStyles.b2Regular.text3,
                              ),
                            ],
                          ),
                          AppSpacing.verticalSpaceXL,
                        ],

                        // Upload Button
                        ElevatedButton(
                          onPressed: isUploading || _selectedFile == null
                              ? null
                              : () => _handleUpload(context, user.uid, user.name),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryAccent,
                            foregroundColor: AppColors.text1,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppBorders.borderRadiusSM,
                            ),
                            disabledBackgroundColor: AppColors.surfaceWhite1,
                            disabledForegroundColor: AppColors.text4,
                          ),
                          child: Text(
                            isUploading ? 'Uploading...' : 'Upload Material',
                            style: AppTextStyles.b1Bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}