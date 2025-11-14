// lib/features/batch/presentation/screens/create_batch_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../home/domain/repositories/batch_repository.dart';
import '../bloc/batch_form_bloc.dart';
import '../widgets/batch_code_display.dart';
import '../widgets/batch_form_field4.dart';

class CreateBatchScreen extends StatefulWidget {
  const CreateBatchScreen({super.key});

  @override
  State<CreateBatchScreen> createState() => _CreateBatchScreenState();
}

class _CreateBatchScreenState extends State<CreateBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context, String userId) {
    if (_formKey.currentState!.validate()) {
      context.read<BatchFormBloc>().add(
        CreateBatchSubmitted(
          batchName: _nameController.text.trim(),
          creatorId: userId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BatchFormBloc(
        batchRepository: BatchRepository(),
      ),
      child: BlocConsumer<BatchFormBloc, BatchFormState>(
        listener: (context, state) {
          if (state is BatchFormError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, batchState) {
          return Scaffold(
            backgroundColor: AppColors.base1,
            appBar: AppBar(
              backgroundColor: AppColors.base1,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.close, color: AppColors.text1),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text('Create New Batch', style: AppTextStyles.h3Bold),
            ),
            body: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }

                final userId = authState.user.uid;

                if (batchState is BatchCreatedSuccess) {
                  return _buildSuccessView(batchState.batch.code);
                }

                return _buildFormView(context, userId, batchState);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormView(
      BuildContext context,
      String userId,
      BatchFormState state,
      ) {
    final isLoading = state is BatchFormLoading;

    return SingleChildScrollView(
      padding: AppSpacing.paddingLG,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Card
            Container(
              padding: AppSpacing.paddingMD,
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withOpacity(0.1),
                borderRadius: AppBorders.borderRadiusSM,
                border: Border.all(
                  color: AppColors.primaryAccent.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primaryAccent,
                    size: 20,
                  ),
                  AppSpacing.horizontalSpaceSM,
                  Expanded(
                    child: Text(
                      'A unique batch code will be generated automatically',
                      style: AppTextStyles.b2Regular.copyWith(
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            AppSpacing.verticalSpaceXL,

            // Batch Name Field
            BatchFormField(
              label: 'Batch Name',
              hint: 'e.g., Physics Grade 12',
              controller: _nameController,
              icon: Icons.class_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter batch name';
                }
                if (value.trim().length < 3) {
                  return 'Name must be at least 3 characters';
                }
                return null;
              },
            ),

            AppSpacing.verticalSpaceXXL,

            // Create Button
            ElevatedButton(
              onPressed: isLoading ? null : () => _handleSubmit(context, userId),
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
              child: isLoading
                  ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.text4),
                ),
              )
                  : Text('Create Batch', style: AppTextStyles.b1Bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView(String code) {
    return Padding(
      padding: AppSpacing.paddingLG,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Success Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.positive.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: AppColors.positive,
              size: 48,
            ),
          ),

          AppSpacing.verticalSpaceXL,

          Text(
            'Batch Created Successfully!',
            style: AppTextStyles.h2Bold,
            textAlign: TextAlign.center,
          ),

          AppSpacing.verticalSpaceMD,

          Text(
            'Share the code below with your students',
            style: AppTextStyles.b1Regular.text3,
            textAlign: TextAlign.center,
          ),

          AppSpacing.verticalSpaceXXL,

          // Batch Code Display
          BatchCodeDisplay(code: code),

          AppSpacing.verticalSpaceXXL,

          // Done Button
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: AppColors.text1,
              padding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 32,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppBorders.borderRadiusSM,
              ),
            ),
            child: Text('Done', style: AppTextStyles.b1Bold),
          ),
        ],
      ),
    );
  }
}