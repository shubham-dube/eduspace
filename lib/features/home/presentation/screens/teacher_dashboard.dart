import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../../batch/presentation/screens/screate_batch_screen.dart';
import '../../domain/models/batch_model.dart';
import '../bloc/home_bloc.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/batch_list_section.dart';

class TeacherDashboard extends StatelessWidget {
  final AppUser user;

  const TeacherDashboard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is HomeError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: AppColors.negative),
                AppSpacing.verticalSpaceMD,
                Text(state.message, style: AppTextStyles.b1Regular.text3),
              ],
            ),
          );
        }

        final stats = state is HomeLoaded ? state.stats : null;
        final List<Batch> batches = state is HomeLoaded ? state.batches : [];

        return RefreshIndicator(
          onRefresh: () async {
            context.read<HomeBloc>().add(LoadHomeData(
              userId: user.uid,
              isTeacher: true,
            ));
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.paddingLG,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Role Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    borderRadius: AppBorders.borderRadiusXS,
                    border: Border.all(
                      color: AppColors.primaryAccent.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school, size: 16, color: AppColors.primaryAccent),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        'Teacher Mode',
                        style: AppTextStyles.s1Bold.copyWith(
                          color: AppColors.primaryAccent,
                        ),
                      ),
                    ],
                  ),
                ),

                AppSpacing.verticalSpaceXL,

                // Stats Section
                Text('Overview', style: AppTextStyles.h3Bold),
                AppSpacing.verticalSpaceMD,

                Row(
                  children: [
                    Expanded(
                      child: StatsCard(
                        icon: Icons.people_outline,
                        label: 'Total Students',
                        value: '${stats?.totalStudents ?? 0}',
                        color: AppColors.primaryAccent,
                      ),
                    ),
                    AppSpacing.horizontalSpaceMD,
                    Expanded(
                      child: StatsCard(
                        icon: Icons.class_outlined,
                        label: 'Active Batches',
                        value: '${stats?.activeBatches ?? 0}',
                        color: AppColors.secondaryAccent,
                      ),
                    ),
                  ],
                ),

                AppSpacing.verticalSpaceXL,

                // Quick Actions
                Text('Quick Actions', style: AppTextStyles.h3Bold),
                AppSpacing.verticalSpaceMD,

                QuickActionCard(
                  icon: Icons.add_circle_outline,
                  title: 'Create New Batch',
                  description: 'Start a new coaching batch',
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreateBatchScreen(),
                      ),
                    );
                    if (result == true && context.mounted) {
                      // Refresh home data
                      context.read<HomeBloc>().add(LoadHomeData(
                        userId: user.uid,
                        isTeacher: true,
                      ));
                    }
                  },
                ),

                AppSpacing.verticalSpaceMD,

                QuickActionCard(
                  icon: Icons.upload_file_outlined,
                  title: 'Upload Material',
                  description: 'Share study materials with students',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Upload Material - Coming Soon')),
                    );
                  },
                ),

                AppSpacing.verticalSpaceMD,

                QuickActionCard(
                  icon: Icons.assignment_outlined,
                  title: 'Create Homework',
                  description: 'Assign homework to your batches',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Create Homework - Coming Soon')),
                    );
                  },
                ),

                AppSpacing.verticalSpaceXL,

                // Batches List
                BatchListSection(
                  batches: batches,
                  userRole: 'teacher',
                  onCreateBatch: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Create Batch - Coming Next')),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}