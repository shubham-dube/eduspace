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

class MarkAttendanceScreen extends StatefulWidget {
  final String batchId;
  final Batch batch;
  final AppUser currentUser;
  final String date;
  final bool isViewOnly;

  const MarkAttendanceScreen({
    super.key,
    required this.batchId,
    required this.batch,
    required this.currentUser,
    required this.date,
    this.isViewOnly = false,
  });

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  final Map<String, bool> _attendance = {};
  final Map<String, String> _remarks = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAttendance();
  }

  Future<void> _initializeAttendance() async {
    // Load existing attendance for this date
    context.read<AttendanceBloc>().add(LoadAttendanceByDate(
      batchId: widget.batchId,
      date: widget.date,
    ));
  }

  void _markAllPresent() {
    setState(() {
      for (var studentId in widget.batch.students) {
        _attendance[studentId] = true;
      }
    });
  }

  void _markAllAbsent() {
    setState(() {
      for (var studentId in widget.batch.students) {
        _attendance[studentId] = false;
      }
    });
  }

  void _toggleAttendance(String studentId) {
    setState(() {
      _attendance[studentId] = !(_attendance[studentId] ?? true);
    });
  }

  void _saveAttendance() {
    if (_attendance.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please mark attendance for at least one student'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }

    // Get student names
    final studentNames = <String, String>{};
    for (var studentId in widget.batch.students) {
      studentNames[studentId] = 'Student'; // You should get actual names
    }

    context.read<AttendanceBloc>().add(MarkAttendance(
      batchId: widget.batchId,
      date: widget.date,
      studentAttendance: _attendance,
      studentNames: studentNames,
      markedBy: widget.currentUser.uid,
      markerName: widget.currentUser.name,
      remarks: _remarks.isEmpty ? null : _remarks,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(widget.date);
    final isToday =
        DateFormat('yyyy-MM-dd').format(DateTime.now()) == widget.date;

    return Scaffold(
      backgroundColor: AppColors.base1,
      appBar: AppBar(
        backgroundColor: AppColors.base1,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isViewOnly ? 'View Attendance' : 'Mark Attendance',
              style: AppTextStyles.h3Bold.text1,
            ),
            Text(
              DateFormat('EEE, MMM dd, yyyy').format(date),
              style: AppTextStyles.s1Regular.text3,
            ),
          ],
        ),
        actions: [
          if (!widget.isViewOnly && !isToday)
            IconButton(
              icon: const Icon(Icons.edit, color: AppColors.primaryAccent),
              onPressed: () {
                // Enable editing
              },
            ),
        ],
      ),
      body: BlocConsumer<AttendanceBloc, AttendanceState>(
        buildWhen: (prev, current)=> current is AttendanceByDateLoaded || current is AttendanceMarked ||
        current is AttendanceMarkError || current is AttendanceMarking ,
        listener: (context, state) {
          if (state is AttendanceByDateLoaded) {
            setState(() {
              _isLoading = false;
              // Load existing attendance
              for (var record in state.records) {
                _attendance[record.studentId] = record.present;
                if (record.remarks != null) {
                  _remarks[record.studentId] = record.remarks!;
                }
              }
              // Initialize missing students as present
              for (var studentId in widget.batch.students) {
                _attendance.putIfAbsent(studentId, () => true);
              }
            });
          }
          if (state is AttendanceMarked) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Attendance marked successfully'),
                backgroundColor: AppColors.positive,
              ),
            );
            Navigator.pop(context);
          }
          if (state is AttendanceMarkError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          if (_isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          final isMarking = state is AttendanceMarking;
          final presentCount =
              _attendance.values.where((present) => present).length;
          final absentCount = _attendance.length - presentCount;

          return Column(
            children: [
              _buildSummaryBar(presentCount, absentCount),
              if (!widget.isViewOnly) ...[
                _buildQuickActions(),
                const Divider(color: AppColors.border1, height: 1),
              ],
              Expanded(
                child: ListView.builder(
                  padding: AppSpacing.paddingLG,
                  itemCount: widget.batch.students.length,
                  itemBuilder: (context, index) {
                    final studentId = widget.batch.students[index];
                    final isPresent = _attendance[studentId] ?? true;

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: AppSpacing.md,
                      ),
                      child: _buildStudentCard(
                        studentId: studentId,
                        studentName: 'Student ${index + 1}',
                        isPresent: isPresent,
                        isViewOnly: widget.isViewOnly,
                      ),
                    );
                  },
                ),
              ),
              if (!widget.isViewOnly) _buildSaveButton(isMarking),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryBar(int presentCount, int absentCount) {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite1,
        border: Border(
          bottom: BorderSide(color: AppColors.border1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.positive,
                  size: 20,
                ),
                AppSpacing.horizontalSpaceXS,
                Text(
                  '$presentCount Present',
                  style: AppTextStyles.b1Bold.copyWith(
                    color: AppColors.positive,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: AppColors.border2,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cancel,
                  color: AppColors.negative,
                  size: 20,
                ),
                AppSpacing.horizontalSpaceXS,
                Text(
                  '$absentCount Absent',
                  style: AppTextStyles.b1Bold.copyWith(
                    color: AppColors.negative,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: AppSpacing.paddingMD,
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite1,
        border: Border(
          bottom: BorderSide(color: AppColors.border1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _markAllPresent,
              icon: const Icon(
                Icons.check_circle_outline,
                size: 18,
                color: AppColors.positive,
              ),
              label: Text(
                'All Present',
                style: AppTextStyles.b2Regular.copyWith(
                  color: AppColors.positive,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.positive.withOpacity(0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorders.borderRadiusSM,
                ),
              ),
            ),
          ),
          AppSpacing.horizontalSpaceMD,
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _markAllAbsent,
              icon: const Icon(
                Icons.cancel_outlined,
                size: 18,
                color: AppColors.negative,
              ),
              label: Text(
                'All Absent',
                style: AppTextStyles.b2Regular.copyWith(
                  color: AppColors.negative,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.negative.withOpacity(0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorders.borderRadiusSM,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard({
    required String studentId,
    required String studentName,
    required bool isPresent,
    required bool isViewOnly,
  }) {
    return InkWell(
      onTap: isViewOnly ? null : () => _toggleAttendance(studentId),
      borderRadius: AppBorders.borderRadiusMD,
      child: Container(
        padding: AppSpacing.paddingMD,
        decoration: BoxDecoration(
          color: isPresent
              ? AppColors.positive.withOpacity(0.05)
              : AppColors.negative.withOpacity(0.05),
          borderRadius: AppBorders.borderRadiusMD,
          border: Border.all(
            color: isPresent
                ? AppColors.positive.withOpacity(0.2)
                : AppColors.negative.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isPresent
                    ? AppColors.positive.withOpacity(0.1)
                    : AppColors.negative.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  studentName[0].toUpperCase(),
                  style: AppTextStyles.h3Bold.copyWith(
                    color: isPresent ? AppColors.positive : AppColors.negative,
                  ),
                ),
              ),
            ),
            AppSpacing.horizontalSpaceMD,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    studentName,
                    style: AppTextStyles.b1Bold.text1,
                  ),
                  AppSpacing.verticalSpaceXS,
                  Row(
                    children: [
                      Icon(
                        isPresent ? Icons.check_circle : Icons.cancel,
                        size: 14,
                        color:
                        isPresent ? AppColors.positive : AppColors.negative,
                      ),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        isPresent ? 'Present' : 'Absent',
                        style: AppTextStyles.s2Regular.copyWith(
                          color: isPresent
                              ? AppColors.positive
                              : AppColors.negative,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isViewOnly)
              Icon(
                isPresent ? Icons.check_circle : Icons.cancel,
                color: isPresent ? AppColors.positive : AppColors.negative,
                size: 32,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(bool isMarking) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: const BoxDecoration(
        color: AppColors.base1,
        border: Border(
          top: BorderSide(color: AppColors.border1),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: isMarking ? null : _saveAttendance,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
            disabledBackgroundColor: AppColors.surfaceWhite2,
            shape: RoundedRectangleBorder(
              borderRadius: AppBorders.borderRadiusSM,
            ),
          ),
          child: isMarking
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.text3,
            ),
          )
              : Text(
            'Save Attendance',
            style: AppTextStyles.b1Bold.copyWith(color: AppColors.base1),
          ),
        ),
      ),
    );
  }
}