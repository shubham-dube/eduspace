import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../../home/domain/models/batch_model.dart';
import '../../domains/repositories/attendance_repository.dart';
import '../bloc/attendance_bloc.dart';
import 'mark_attendance_screen.dart';
import 'attendance_history_screen.dart';
import 'attendance_stats_screen.dart';

class AttendanceScreen extends StatefulWidget {
  final String batchId;
  final Batch batch;
  final AppUser currentUser;

  const AttendanceScreen({
    super.key,
    required this.batchId,
    required this.batch,
    required this.currentUser,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool isTeacher = false;

  @override
  void initState() {
    isTeacher = widget.batch.teachers.contains(widget.currentUser.uid);
    context.read<AttendanceBloc>().add(
        LoadAttendanceSessions(
      batchId: widget.batchId,
      totalStudents: widget.batch.students.length,
    ));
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
          'Attendance',
          style: AppTextStyles.h2Bold.text1,
        ),
      ),
      body: BlocConsumer<AttendanceBloc, AttendanceState>(
        buildWhen: (prev, curr) => curr is AttendanceSessionsLoadError || curr is SessionsLoading || curr is AttendanceSessionsLoaded ,
        listener: (context, state) {
          if (state is AttendanceSessionsLoadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SessionsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is AttendanceSessionsLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<AttendanceBloc>().add(LoadAttendanceSessions(
                  batchId: widget.batchId,
                  totalStudents: widget.batch.students.length,
                ));
              },
              color: AppColors.primaryAccent,
              backgroundColor: AppColors.base2,
              child: ListView(
                padding: AppSpacing.paddingLG,
                children: [
                  if (isTeacher) _buildQuickActions(context),
                  AppSpacing.verticalSpaceLG,
                  _buildOverviewCards(state),
                  AppSpacing.verticalSpaceLG,
                  _buildSectionHeader('Recent Sessions'),
                  AppSpacing.verticalSpaceMD,
                  if (state.dates.isEmpty)
                    _buildEmptyState()
                  else
                    ...state.dates.take(10).map((date) {
                      final session = state.sessions[date]!;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.md,
                        ),
                        child: _buildSessionCard(context, session),
                      );
                    }),
                  if (state.dates.length > 10) ...[
                    AppSpacing.verticalSpaceMD,
                    _buildViewAllButton(context),
                  ],
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context: context,
            label: 'Mark Today',
            icon: Icons.check_circle_outline,
            color: AppColors.primaryAccent,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MarkAttendanceScreen(
                    batchId: widget.batchId,
                    batch: widget.batch,
                    currentUser: widget.currentUser,
                    date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                  ),
                ),
              );
            },
          ),
        ),
        AppSpacing.horizontalSpaceMD,
        Expanded(
          child: _buildActionButton(
            context: context,
            label: 'View Stats',
            icon: Icons.analytics_outlined,
            color: AppColors.secondaryAccent,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AttendanceStatsScreen(
                    batchId: widget.batchId,
                    batchName: widget.batch.name,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppBorders.borderRadiusMD,
      child: Container(
        padding: AppSpacing.paddingMD,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: AppBorders.borderRadiusMD,
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            AppSpacing.verticalSpaceSM,
            Text(
              label,
              style: AppTextStyles.b2Bold.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCards(AttendanceSessionsLoaded state) {
    final totalSessions = state.dates.length;
    final recentSessions = state.dates.take(5).toList();

    double avgAttendance = 0.0;
    if (recentSessions.isNotEmpty) {
      final percentages = recentSessions.map((date) {
        final session = state.sessions[date]!;
        return session.attendancePercentage;
      });
      avgAttendance = percentages.reduce((a, b) => a + b) / percentages.length;
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Sessions',
            '$totalSessions',
            Icons.calendar_month,
            AppColors.primaryAccent,
          ),
        ),
        AppSpacing.horizontalSpaceMD,
        Expanded(
          child: _buildStatCard(
            'Avg Attendance',
            '${avgAttendance.toStringAsFixed(1)}%',
            Icons.people,
            AppColors.positive,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(color: AppColors.border1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          AppSpacing.verticalSpaceSM,
          Text(
            value,
            style: AppTextStyles.h2Bold.text1,
          ),
          AppSpacing.verticalSpaceXS,
          Text(
            label,
            style: AppTextStyles.s2Regular.text3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.h3Bold.text2,
    );
  }

  Widget _buildSessionCard(BuildContext context, session) {
    final date = DateTime.parse(session.date);
    final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) ==
        session.date;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MarkAttendanceScreen(
              batchId: widget.batchId,
              batch: widget.batch,
              currentUser: widget.currentUser,
              date: session.date,
              isViewOnly: !isTeacher,
            ),
          ),
        );
      },
      borderRadius: AppBorders.borderRadiusMD,
      child: Container(
        padding: AppSpacing.paddingMD,
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite1,
          borderRadius: AppBorders.borderRadiusMD,
          border: Border.all(color: AppColors.border1),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getAttendanceColor(session.attendancePercentage)
                    .withOpacity(0.1),
                borderRadius: AppBorders.borderRadiusSM,
              ),
              child: Center(
                child: Text(
                  DateFormat('dd').format(date),
                  style: AppTextStyles.h3Bold.copyWith(
                    color: _getAttendanceColor(session.attendancePercentage),
                  ),
                ),
              ),
            ),
            AppSpacing.horizontalSpaceMD,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        DateFormat('EEE, MMM dd, yyyy').format(date),
                        style: AppTextStyles.b1Bold.text1,
                      ),
                      if (isToday) ...[
                        AppSpacing.horizontalSpaceSM,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryAccent.withOpacity(0.1),
                            borderRadius: AppBorders.borderRadiusXS,
                          ),
                          child: Text(
                            'Today',
                            style: AppTextStyles.s2Regular.copyWith(
                              color: AppColors.secondaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  AppSpacing.verticalSpaceXS,
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 14,
                        color: AppColors.positive,
                      ),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        '${session.presentCount} Present',
                        style: AppTextStyles.s2Regular.text3,
                      ),
                      AppSpacing.horizontalSpaceSM,
                      Icon(
                        Icons.cancel,
                        size: 14,
                        color: AppColors.negative,
                      ),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        '${session.absentCount} Absent',
                        style: AppTextStyles.s2Regular.text3,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getAttendanceColor(session.attendancePercentage)
                    .withOpacity(0.1),
                borderRadius: AppBorders.borderRadiusXS,
                border: Border.all(
                  color: _getAttendanceColor(session.attendancePercentage)
                      .withOpacity(0.3),
                ),
              ),
              child: Text(
                '${session.attendancePercentage.toStringAsFixed(0)}%',
                style: AppTextStyles.b2Bold.copyWith(
                  color: _getAttendanceColor(session.attendancePercentage),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          AppSpacing.verticalSpaceXXL,
          Icon(
            Icons.event_available_outlined,
            size: 80,
            color: AppColors.text5,
          ),
          AppSpacing.verticalSpaceLG,
          Text(
            'No Attendance Records',
            style: AppTextStyles.h3Bold.text2,
          ),
          AppSpacing.verticalSpaceSM,
          Text(
            isTeacher
                ? 'Mark attendance to get started'
                : 'No attendance has been marked yet',
            style: AppTextStyles.b2Regular.text3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildViewAllButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AttendanceHistoryScreen(
                batchId: widget.batchId,
                batchName: widget.batch.name,
              ),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border2),
          shape: RoundedRectangleBorder(
            borderRadius: AppBorders.borderRadiusSM,
          ),
        ),
        child: Text(
          'View All Sessions',
          style: AppTextStyles.b1Regular.text2,
        ),
      ),
    );
  }

  Color _getAttendanceColor(double percentage) {
    if (percentage >= 75) return AppColors.positive;
    if (percentage >= 50) return AppColors.secondaryAccent;
    return AppColors.negative;
  }
}