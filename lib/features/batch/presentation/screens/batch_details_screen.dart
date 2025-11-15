// lib/features/batch/presentation/screens/batch_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../announcement/presentations/screens/announcement_screen.dart';
import '../../../attendance/presentations/screens/attendance_screen.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../home/domain/repositories/batch_repository.dart';
import '../../../homework/presentation/screens/homework_screen.dart';
import '../../../materials/presentation/screens/materials_screen.dart';
import '../../../tests/presentations/screens/tests_screen.dart';
import '../bloc/batch_form_bloc.dart';
import '../widgets/batch_header.dart';
import '../widgets/batch_members_section.dart';
import '../widgets/batch_module_card.dart';

class BatchDetailsScreen extends StatelessWidget {
  final String batchId;

  const BatchDetailsScreen({
    super.key,
    required this.batchId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BatchFormBloc(
        batchRepository: BatchRepository(),
      )..add(LoadBatchDetails(batchId)),
      child: BlocConsumer<BatchFormBloc, BatchFormState>(
        listener: (context, state) {
          if (state is BatchLeftSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Left batch successfully',
                  style: AppTextStyles.b2Regular,
                ),
                backgroundColor: AppColors.positive,
              ),
            );
            Navigator.pop(context, true);
          } else if (state is BatchDeletedSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Batch deleted successfully',
                  style: AppTextStyles.b2Regular,
                ),
                backgroundColor: AppColors.positive,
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
          if (batchState is BatchFormLoading) {
            return Scaffold(
              backgroundColor: AppColors.base1,
              appBar: AppBar(
                backgroundColor: AppColors.base1,
                elevation: 0,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (batchState is BatchFormError) {
            return Scaffold(
              backgroundColor: AppColors.base1,
              appBar: AppBar(
                backgroundColor: AppColors.base1,
                elevation: 0,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: AppColors.negative),
                    AppSpacing.verticalSpaceMD,
                    Text(batchState.message, style: AppTextStyles.b1Regular.text3),
                  ],
                ),
              ),
            );
          }

          if (batchState is! BatchDetailsLoaded) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final batch = batchState.batch;

          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              if (authState is! Authenticated) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final currentUserId = authState.user.uid;
              final isCreator = batch.createdBy == currentUserId;
              final isTeacher = batch.teachers.contains(currentUserId);
              final isStudent = batch.students.contains(currentUserId);

              return Scaffold(
                backgroundColor: AppColors.base1,
                appBar: AppBar(
                  backgroundColor: AppColors.base1,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: AppColors.text1),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text('Batch Details', style: AppTextStyles.h3Bold),
                  actions: [
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: AppColors.text1),
                      color: AppColors.base2,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorders.borderRadiusSM,
                        side: BorderSide(color: AppColors.border1),
                      ),
                      onSelected: (value) {
                        if (value == 'leave') {
                          _showLeaveDialog(context, currentUserId);
                        } else if (value == 'delete') {
                          _showDeleteDialog(context, currentUserId);
                        }
                      },
                      itemBuilder: (context) => [
                        if (isStudent && !isCreator)
                          PopupMenuItem(
                            value: 'leave',
                            child: Row(
                              children: [
                                Icon(Icons.exit_to_app, color: AppColors.negative, size: 20),
                                AppSpacing.horizontalSpaceSM,
                                Text('Leave Batch', style: AppTextStyles.b2Regular),
                              ],
                            ),
                          ),
                        if (isCreator)
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: AppColors.negative, size: 20),
                                AppSpacing.horizontalSpaceSM,
                                Text('Delete Batch', style: AppTextStyles.b2Regular),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                body: SingleChildScrollView(
                  padding: AppSpacing.paddingLG,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Batch Header
                      BatchHeader(
                        batch: batch,
                        isCreator: isCreator,
                      ),

                      AppSpacing.verticalSpaceXL,

                      // Modules Section
                      Text('Modules', style: AppTextStyles.h3Bold),
                      AppSpacing.verticalSpaceMD,

                      BatchModuleCard(
                        icon: Icons.folder_outlined,
                        title: 'Materials',
                        description: 'Study materials and resources',
                        color: AppColors.primaryAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MaterialsScreen(batch: batch),
                            ),
                          );
                        },
                      ),

                      AppSpacing.verticalSpaceMD,

                      BatchModuleCard(
                        icon: Icons.assignment_outlined,
                        title: 'Homework',
                        description: 'Assignments and submissions',
                        color: AppColors.secondaryAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HomeworkScreen(
                                batchId: batchId,
                                currentUser: authState.user,
                              ),
                            ),
                          );
                        },
                      ),

                      AppSpacing.verticalSpaceMD,

                      BatchModuleCard(
                        icon: Icons.quiz_outlined,
                        title: 'Tests',
                        description: 'Tests and assessments',
                        color: AppColors.primaryAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TestsScreen(
                                batchId: batchId,
                                currentUser: authState.user,
                              ),
                            ),
                          );
                        },
                      ),

                      AppSpacing.verticalSpaceMD,

                      BatchModuleCard(
                        icon: Icons.checklist_outlined,
                        title: 'Attendance',
                        description: 'Track attendance records',
                        color: AppColors.positive,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AttendanceScreen(
                                batchId: batchId,
                                batch: batch,
                                currentUser: authState.user,
                              ),
                            ),
                          );
                        },
                      ),

                      AppSpacing.verticalSpaceMD,

                      BatchModuleCard(
                        icon: Icons.announcement_outlined,
                        title: 'Announcements',
                        description: 'Important updates and notices',
                        color: AppColors.secondaryAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AnnouncementsScreen(
                                batchId: batchId,
                                currentUser: authState.user,
                              ),
                            ),
                          );
                        },
                      ),

                      AppSpacing.verticalSpaceXXL,

                      // Members Section
                      BatchMembersSection(batch: batch),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showLeaveDialog(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.base2,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorders.borderRadiusMD,
          side: BorderSide(color: AppColors.border1),
        ),
        title: Text('Leave Batch?', style: AppTextStyles.h3Bold),
        content: Text(
          'Are you sure you want to leave this batch? You will need the batch code to rejoin.',
          style: AppTextStyles.b2Regular.text3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTextStyles.b2Bold.text3),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<BatchFormBloc>().add(
                LeaveBatchRequested(
                  batchId: batchId,
                  studentId: userId,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negative,
              foregroundColor: AppColors.text1,
            ),
            child: Text('Leave', style: AppTextStyles.b2Bold),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.base2,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorders.borderRadiusMD,
          side: BorderSide(color: AppColors.border1),
        ),
        title: Text('Delete Batch?', style: AppTextStyles.h3Bold),
        content: Text(
          'Are you sure you want to delete this batch? This action cannot be undone and all data will be lost.',
          style: AppTextStyles.b2Regular.text3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTextStyles.b2Bold.text3),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<BatchFormBloc>().add(
                DeleteBatchRequested(
                  batchId: batchId,
                  creatorId: userId,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negative,
              foregroundColor: AppColors.text1,
            ),
            child: Text('Delete', style: AppTextStyles.b2Bold),
          ),
        ],
      ),
    );
  }
}