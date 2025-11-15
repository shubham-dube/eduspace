import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domains/models/attendance_model.dart';
import '../../domains/repositories/attendance_repository.dart';
import '../bloc/attendance_bloc.dart';
import 'student_attendance_details_screen.dart';

class AttendanceStatsScreen extends StatefulWidget {
  final String batchId;
  final String batchName;

  const AttendanceStatsScreen({
    super.key,
    required this.batchId,
    required this.batchName,
  });

  @override
  State<AttendanceStatsScreen> createState() => _AttendanceStatsScreenState();
}

class _AttendanceStatsScreenState extends State<AttendanceStatsScreen> {

  @override
  void initState() {
    context.read<AttendanceBloc>().add(LoadAllStudentsStats(batchId: widget.batchId, studentIds: [], studentNames: {}));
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
          icon: Icon(Icons.arrow_back, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attendance Statistics', style: AppTextStyles.h3Bold),
            Text(widget.batchName, style: AppTextStyles.s1Regular.text3),
          ],
        ),
      ),
      body: BlocBuilder<AttendanceBloc, AttendanceState>(
        buildWhen: (prev, curr) => curr is AttendanceStatsLoadError || curr is  AttendanceStatsLoading || curr is AllStudentsStatsLoaded,
        builder: (context, state) {
          if (state is AttendanceStatsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AttendanceStatsLoadError) {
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

          if (state is! AllStudentsStatsLoaded) {
            return const SizedBox();
          }

          final stats = state.stats;

          if (stats.isEmpty) {
            return _buildEmptyState();
          }

          // Calculate overall stats
          final totalSessions = stats.first.totalClasses;
          final avgAttendance = stats.fold<double>(
            0.0,
                (sum, stat) => sum + stat.attendancePercentage,
          ) /
              stats.length;

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AttendanceBloc>().add(LoadAllStudentsStats(batchId: widget.batchId, studentIds: [], studentNames: {}));
              // await Future.delayed(const Duration(milliseconds: 500));
            },
            child: Column(
              children: [
                // Overall Stats Header
                Container(
                  margin: AppSpacing.paddingHorizontalLG,
                  padding: AppSpacing.paddingLG,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite1,
                    borderRadius: AppBorders.borderRadiusMD,
                    border: Border.all(color: AppColors.border1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildOverallStat(
                        'Total Sessions',
                        '$totalSessions',
                        Icons.calendar_today,
                      ),
                      _buildOverallStat(
                        'Total Students',
                        '${stats.length}',
                        Icons.people,
                      ),
                      _buildOverallStat(
                        'Avg Attendance',
                        '${avgAttendance.toStringAsFixed(1)}%',
                        Icons.trending_up,
                      ),
                    ],
                  ),
                ),

                AppSpacing.verticalSpaceLG,

                // Student List Header
                Padding(
                  padding: AppSpacing.paddingHorizontalLG,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Student Statistics', style: AppTextStyles.h3Bold),
                      Text(
                        '${stats.length} students',
                        style: AppTextStyles.s1Regular.text3,
                      ),
                    ],
                  ),
                ),

                AppSpacing.verticalSpaceMD,

                // Students List
                Expanded(
                  child: ListView.separated(
                    padding: AppSpacing.paddingHorizontalLG,
                    itemCount: stats.length,
                    separatorBuilder: (_, __) => AppSpacing.verticalSpaceMD,
                    itemBuilder: (context, index) {
                      return _StudentStatsCard(
                        stats: stats[index],
                        onTap: () => _viewStudentDetails(context, stats[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverallStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryAccent, size: 24),
        AppSpacing.verticalSpaceXS,
        Text(value, style: AppTextStyles.h3Bold),
        Text(label, style: AppTextStyles.s1Regular.text3),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: AppBorders.borderRadiusLG,
            ),
            child: Icon(
              Icons.analytics_outlined,
              size: 40,
              color: AppColors.text4,
            ),
          ),
          AppSpacing.verticalSpaceXL,
          Text('No Statistics Available', style: AppTextStyles.h3Bold),
          AppSpacing.verticalSpaceXS,
          Text(
            'Mark attendance to see statistics',
            style: AppTextStyles.b2Regular.text3,
          ),
        ],
      ),
    );
  }

  void _viewStudentDetails(BuildContext context, StudentAttendanceStats stats) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentAttendanceDetailScreen(
          batchId: widget.batchId,
          batchName: widget.batchName,
          studentStats: stats,
        ),
      ),
    );
  }
}

class _StudentStatsCard extends StatelessWidget {
  final StudentAttendanceStats stats;
  final VoidCallback onTap;

  const _StudentStatsCard({
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusMD,
          child: Padding(
            padding: AppSpacing.paddingLG,
            child: Row(
              children: [
                // Student Avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getGradeColor(stats.attendanceGrade).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      stats.studentName[0].toUpperCase(),
                      style: AppTextStyles.h3Bold.copyWith(
                        color: _getGradeColor(stats.attendanceGrade),
                      ),
                    ),
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Student Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stats.studentName, style: AppTextStyles.b1Bold),
                      AppSpacing.verticalSpaceXS,
                      Row(
                        children: [
                          _buildBadge(stats.attendanceGrade),
                          AppSpacing.horizontalSpaceXS,
                          Text(
                            '${stats.presentCount}/${stats.totalClasses} present',
                            style: AppTextStyles.s1Regular.text3,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Percentage
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${stats.attendancePercentage.toStringAsFixed(1)}%',
                      style: AppTextStyles.h3Bold.copyWith(
                        color: _getGradeColor(stats.attendanceGrade),
                      ),
                    ),
                    AppSpacing.verticalSpaceXS,
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.text4,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String grade) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getGradeColor(grade).withOpacity(0.1),
        borderRadius: AppBorders.borderRadiusXS,
      ),
      child: Text(
        grade,
        style: AppTextStyles.s2Regular.copyWith(
          color: _getGradeColor(grade),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'Excellent':
        return AppColors.positive;
      case 'Good':
        return AppColors.primaryAccent;
      case 'Average':
        return AppColors.secondaryAccent;
      default:
        return AppColors.negative;
    }
  }
}