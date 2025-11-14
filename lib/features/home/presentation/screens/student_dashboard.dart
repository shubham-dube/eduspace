import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../../batch/presentation/screens/join_batch_screen.dart';
import '../../domain/models/batch_model.dart';
import '../bloc/home_bloc.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/batch_list_section.dart';

class StudentDashboard extends StatelessWidget {
  final AppUser user;

  const StudentDashboard({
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
        final pendingTasks = (stats?.pendingHomework ?? 0) + (stats?.pendingTests ?? 0);

        return RefreshIndicator(
          onRefresh: () async {
            context.read<HomeBloc>().add(LoadHomeData(
              userId: user.uid,
              isTeacher: false,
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
                    color: AppColors.secondaryAccent.withOpacity(0.1),
                    borderRadius: AppBorders.borderRadiusXS,
                    border: Border.all(
                      color: AppColors.secondaryAccent.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person, size: 16, color: AppColors.secondaryAccent),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        'Student Mode',
                        style: AppTextStyles.s1Bold.copyWith(
                          color: AppColors.secondaryAccent,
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
                        icon: Icons.class_outlined,
                        label: 'Joined Batches',
                        value: '${stats?.activeBatches ?? 0}',
                        color: AppColors.primaryAccent,
                      ),
                    ),
                    AppSpacing.horizontalSpaceMD,
                    Expanded(
                      child: StatsCard(
                        icon: Icons.assignment_outlined,
                        label: 'Pending Tasks',
                        value: '$pendingTasks',
                        color: AppColors.negative,
                      ),
                    ),
                  ],
                ),

                AppSpacing.verticalSpaceXL,

                // Quick Actions
                Text('Quick Actions', style: AppTextStyles.h3Bold),
                AppSpacing.verticalSpaceMD,

                QuickActionCard(
                  icon: Icons.qr_code_scanner_outlined,
                  title: 'Join New Batch',
                  description: 'Enter batch code to join',
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const JoinBatchScreen(),
                      ),
                    );
                    if (result == true && context.mounted) {
                      // Refresh home data
                      context.read<HomeBloc>().add(LoadHomeData(
                        userId: user.uid,
                        isTeacher: false,
                      ));
                    }
                  },
                ),

                AppSpacing.verticalSpaceMD,

                QuickActionCard(
                  icon: Icons.folder_outlined,
                  title: 'Browse Materials',
                  description: 'Access study materials',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Materials - Coming Soon')),
                    );
                  },
                ),

                AppSpacing.verticalSpaceMD,

                QuickActionCard(
                  icon: Icons.assignment_turned_in_outlined,
                  title: 'Submit Homework',
                  description: 'View and submit pending homework',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Homework - Coming Soon')),
                    );
                  },
                ),

                AppSpacing.verticalSpaceXL,

                // Batches List
                BatchListSection(
                  batches: batches,
                  userRole: 'student',
                  onJoinBatch: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Join Batch - Coming Next')),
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