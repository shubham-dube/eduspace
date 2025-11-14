// lib/features/batch/presentation/screens/join_batch_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../home/domain/repositories/batch_repository.dart';
import '../bloc/batch_form_bloc.dart';
import '../widgets/batch_form_field4.dart';

class JoinBatchScreen extends StatefulWidget {
  const JoinBatchScreen({super.key});

  @override
  State<JoinBatchScreen> createState() => _JoinBatchScreenState();
}

class _JoinBatchScreenState extends State<JoinBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context, String userId) {
    if (_formKey.currentState!.validate()) {
      context.read<BatchFormBloc>().add(
        JoinBatchSubmitted(
          batchCode: _codeController.text.trim().toUpperCase(),
          studentId: userId,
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
          if (state is BatchJoinedSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Joined ${state.batch.name} successfully!',
                  style: AppTextStyles.b2Regular,
                ),
                backgroundColor: AppColors.positive,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorders.borderRadiusSM,
                ),
              ),
            );
            Navigator.pop(context, true);
          } else if (state is BatchFormError) {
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
              title: Text('Join Batch', style: AppTextStyles.h3Bold),
            ),
            body: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }

                final userId = authState.user.uid;
                final isLoading = batchState is BatchFormLoading;

                return SingleChildScrollView(
                  padding: AppSpacing.paddingLG,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Illustration
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite1,
                            borderRadius: AppBorders.borderRadiusMD,
                            border: Border.all(color: AppColors.border1),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.qr_code_scanner,
                              size: 80,
                              color: AppColors.secondaryAccent,
                            ),
                          ),
                        ),

                        AppSpacing.verticalSpaceXL,

                        // Info Card
                        Container(
                          padding: AppSpacing.paddingMD,
                          decoration: BoxDecoration(
                            color: AppColors.secondaryAccent.withOpacity(0.1),
                            borderRadius: AppBorders.borderRadiusSM,
                            border: Border.all(
                              color: AppColors.secondaryAccent.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.secondaryAccent,
                                size: 20,
                              ),
                              AppSpacing.horizontalSpaceSM,
                              Expanded(
                                child: Text(
                                  'Enter the batch code shared by your teacher',
                                  style: AppTextStyles.b2Regular.copyWith(
                                    color: AppColors.secondaryAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        AppSpacing.verticalSpaceXL,

                        // Batch Code Field
                        BatchFormField(
                          label: 'Batch Code',
                          hint: 'e.g., ABC123',
                          controller: _codeController,
                          icon: Icons.qr_code_2,
                          isCode: true,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter batch code';
                            }
                            if (value.trim().length != 6) {
                              return 'Batch code must be 6 characters';
                            }
                            return null;
                          },
                        ),

                        AppSpacing.verticalSpaceXXL,

                        // Join Button
                        ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () => _handleSubmit(context, userId),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryAccent,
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
                              valueColor: AlwaysStoppedAnimation(
                                AppColors.text4,
                              ),
                            ),
                          )
                              : Text('Join Batch', style: AppTextStyles.b1Bold),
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