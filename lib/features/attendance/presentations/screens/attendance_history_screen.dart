import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domains/models/attendance_model.dart';
import '../../domains/repositories/attendance_repository.dart';
import '../bloc/attendance_bloc.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  final String batchId;
  final String batchName;
  final bool isTeacher;

  const AttendanceHistoryScreen({
    super.key,
    required this.batchId,
    required this.batchName,
    this.isTeacher = true,
  });

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {

  @override
  void initState() {
    context.read<AttendanceBloc>().add(LoadAttendanceSessions(batchId: widget.batchId, totalStudents: 0));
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
            Text('Attendance History', style: AppTextStyles.h3Bold),
            Text(
              widget.batchName,
              style: AppTextStyles.s1Regular.text3,
            ),
          ],
        ),
      ),
      body: BlocBuilder<AttendanceBloc, AttendanceState>(
        buildWhen: (prev, curr) => curr is AttendanceLoading || curr is AttendanceError || curr is AttendanceSessionsLoaded,
        builder: (context, state) {
          if (state is AttendanceLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AttendanceError) {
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

          if (state is! AttendanceSessionsLoaded) {
            return const SizedBox();
          }

          final sessions = state.sessions.values.toList();

          if (sessions.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AttendanceBloc>().add(LoadAttendanceSessions(batchId: widget.batchId, totalStudents: 0));
              // await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView.separated(
              padding: AppSpacing.paddingLG,
              itemCount: sessions.length,
              separatorBuilder: (_, __) => AppSpacing.verticalSpaceMD,
              itemBuilder: (context, index) {
                return _AttendanceSessionCard(
                  session: sessions[index],
                  isTeacher: widget.isTeacher,
                  onTap: () => _viewSessionDetails(context, sessions[index]),
                );
              },
            ),
          );
        },
      ),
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
              Icons.calendar_today_outlined,
              size: 40,
              color: AppColors.text4,
            ),
          ),
          AppSpacing.verticalSpaceXL,
          Text('No Attendance Records', style: AppTextStyles.h3Bold),
          AppSpacing.verticalSpaceXS,
          Text(
            'Attendance records will appear here',
            style: AppTextStyles.b2Regular.text3,
          ),
        ],
      ),
    );
  }

  void _viewSessionDetails(BuildContext context, AttendanceSession session) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.base1,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _SessionDetailsModal(session: session),
    );
  }
}

class _AttendanceSessionCard extends StatelessWidget {
  final AttendanceSession session;
  final bool isTeacher;
  final VoidCallback onTap;

  const _AttendanceSessionCard({
    required this.session,
    required this.isTeacher,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final attendanceRate = session.totalStudents > 0
        ? (session.presentCount / session.totalStudents * 100)
        : 0.0;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _getColor(attendanceRate).withOpacity(0.1),
                        borderRadius: AppBorders.borderRadiusSM,
                      ),
                      child: Icon(
                        Icons.calendar_today,
                        color: _getColor(attendanceRate),
                        size: 24,
                      ),
                    ),
                    AppSpacing.horizontalSpaceMD,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            // DateFormat('EEEE, MMMM d, y').format(session.date),
                            session.date,
                            style: AppTextStyles.b1Bold,
                          ),
                          AppSpacing.verticalSpaceXS,
                          Text(
                            '${attendanceRate.toStringAsFixed(1)}% Present',
                            style: AppTextStyles.s1Regular.copyWith(
                              color: _getColor(attendanceRate),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppColors.text4,
                    ),
                  ],
                ),
                AppSpacing.verticalSpaceMD,
                Container(
                  padding: AppSpacing.paddingMD,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite2,
                    borderRadius: AppBorders.borderRadiusXS,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat(
                        'Total',
                        '${session.totalStudents}',
                        AppColors.text2,
                      ),
                      _buildStat(
                        'Present',
                        '${session.presentCount}',
                        AppColors.positive,
                      ),
                      _buildStat(
                        'Absent',
                        '${session.absentCount}',
                        AppColors.negative,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.h3Bold.copyWith(color: color)),
        AppSpacing.verticalSpaceXS,
        Text(label, style: AppTextStyles.s1Regular.text3),
      ],
    );
  }

  Color _getColor(double percentage) {
    if (percentage >= 75) return AppColors.positive;
    if (percentage >= 50) return AppColors.primaryAccent;
    return AppColors.negative;
  }
}

class _SessionDetailsModal extends StatelessWidget {
  final AttendanceSession session;

  const _SessionDetailsModal({required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingXL,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border2,
                borderRadius: AppBorders.borderRadiusCircle,
              ),
            ),
          ),
          AppSpacing.verticalSpaceXL,
          Text(
            'Attendance Details',
            style: AppTextStyles.h2Bold,
          ),
          AppSpacing.verticalSpaceMD,
          Text(
            // DateFormat('EEEE, MMMM d, y').format(session.date),
            session.date,
            style: AppTextStyles.b1Regular.text3,
          ),
          AppSpacing.verticalSpaceXL,
          _buildDetailRow('Total Students', '${session.totalStudents}'),
          AppSpacing.verticalSpaceMD,
          _buildDetailRow('Present', '${session.presentCount}', AppColors.positive),
          AppSpacing.verticalSpaceMD,
          _buildDetailRow('Absent', '${session.absentCount}', AppColors.negative),
          AppSpacing.verticalSpaceXL,
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: AppTextStyles.b1Bold),
            ),
          ),
          AppSpacing.verticalSpaceMD,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.b1Regular.text2),
        Text(
          value,
          style: AppTextStyles.b1Bold.copyWith(
            color: valueColor ?? AppColors.text1,
          ),
        ),
      ],
    );
  }
}