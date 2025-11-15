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

class StudentAttendanceDetailScreen extends StatefulWidget {
  final String batchId;
  final String batchName;
  final StudentAttendanceStats studentStats;

  const StudentAttendanceDetailScreen({
    super.key,
    required this.batchId,
    required this.batchName,
    required this.studentStats,
  });

  @override
  State<StudentAttendanceDetailScreen> createState() => _StudentAttendanceDetailScreenState();
}

class _StudentAttendanceDetailScreenState extends State<StudentAttendanceDetailScreen> {

  @override
  void initState() {
    context.read<AttendanceBloc>().add(LoadStudentAttendance(
      batchId: widget.batchId,
      studentId: widget.studentStats.studentId,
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
          icon: Icon(Icons.arrow_back, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attendance Details', style: AppTextStyles.h3Bold),
            Text(widget.batchName, style: AppTextStyles.s1Regular.text3),
          ],
        ),
      ),
      body: Column(
        children: [
          // Student Header
          Container(
            width: double.infinity,
            padding: AppSpacing.paddingXL,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              border: Border(
                bottom: BorderSide(color: AppColors.border1),
              ),
            ),
            child: Column(
              children: [
                // Student Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _getGradeColor(widget.studentStats.attendanceGrade).withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _getGradeColor(widget.studentStats.attendanceGrade),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      widget.studentStats.studentName[0].toUpperCase(),
                      style: AppTextStyles.h1Bold.copyWith(
                        color: _getGradeColor(widget.studentStats.attendanceGrade),
                      ),
                    ),
                  ),
                ),

                AppSpacing.verticalSpaceMD,

                Text(
                  widget.studentStats.studentName,
                  style: AppTextStyles.h2Bold,
                ),

                AppSpacing.verticalSpaceXS,

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getGradeColor(widget.studentStats.attendanceGrade).withOpacity(0.1),
                    borderRadius: AppBorders.borderRadiusXS,
                  ),
                  child: Text(
                    widget.studentStats.attendanceGrade,
                    style: AppTextStyles.b2Bold.copyWith(
                      color: _getGradeColor(widget.studentStats.attendanceGrade),
                    ),
                  ),
                ),

                AppSpacing.verticalSpaceXL,

                // Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatColumn(
                      'Attendance',
                      '${widget.studentStats.attendancePercentage.toStringAsFixed(1)}%',
                      _getGradeColor(widget.studentStats.attendanceGrade),
                    ),
                    _buildStatColumn(
                      'Present',
                      '${widget.studentStats.presentCount}',
                      AppColors.positive,
                    ),
                    _buildStatColumn(
                      'Absent',
                      '${widget.studentStats.absentCount}',
                      AppColors.negative,
                    ),
                    _buildStatColumn(
                      'Total',
                      '${widget.studentStats.totalClasses}',
                      AppColors.text2,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Records List
          Expanded(
            child: BlocBuilder<AttendanceBloc, AttendanceState>(
              buildWhen: (prev, curr) => curr is StudentAttendanceLoaded || curr is StudentAttendanceLoadError || curr is StudentAttendanceLoading,
              builder: (context, state) {
                if (state is StudentAttendanceLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is StudentAttendanceLoadError) {
                  return Center(
                    child: Text(state.message, style: AppTextStyles.b1Regular.text3),
                  );
                }

                if (state is! StudentAttendanceLoaded) {
                  return const SizedBox();
                }

                final records = state.records;

                if (records.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.separated(
                  padding: AppSpacing.paddingLG,
                  itemCount: records.length,
                  separatorBuilder: (_, __) => AppSpacing.verticalSpaceMD,
                  itemBuilder: (context, index) {
                    return _AttendanceRecordCard(record: records[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h3Bold.copyWith(color: color),
        ),
        AppSpacing.verticalSpaceXS,
        Text(label, style: AppTextStyles.s1Regular.text3),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 64, color: AppColors.text4),
          AppSpacing.verticalSpaceMD,
          Text('No Records Yet', style: AppTextStyles.b1Bold.text3),
        ],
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

class _AttendanceRecordCard extends StatelessWidget {
  final AttendanceRecord record;

  const _AttendanceRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(
          color: record.present ? AppColors.positive.withOpacity(0.3) : AppColors.negative.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          // Status Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: record.present
                  ? AppColors.positive.withOpacity(0.1)
                  : AppColors.negative.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              record.present ? Icons.check_circle : Icons.cancel,
              color: record.present ? AppColors.positive : AppColors.negative,
              size: 24,
            ),
          ),

          AppSpacing.horizontalSpaceMD,

          // Date and Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // DateFormat('EEEE, MMM d, y').format(record.date),
                  record.date,
                  style: AppTextStyles.b1Bold,
                ),
                AppSpacing.verticalSpaceXS,
                Text(
                  record.present ? 'Present' : 'Absent',
                  style: AppTextStyles.s1Regular.copyWith(
                    color: record.present ? AppColors.positive : AppColors.negative,
                  ),
                ),
              ],
            ),
          ),

          // Time
          Text(
            DateFormat('h:mm a').format(record.timestamp),
            style: AppTextStyles.s1Regular.text3,
          ),
        ],
      ),
    );
  }
}