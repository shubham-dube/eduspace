part of 'attendance_bloc.dart';

abstract class AttendanceEvent {}

// Load attendance for a specific date
class LoadAttendanceByDate extends AttendanceEvent {
  final String batchId;
  final String date;

  LoadAttendanceByDate({
    required this.batchId,
    required this.date,
  });
}

// Load all attendance records
class LoadAllAttendance extends AttendanceEvent {
  final String batchId;
  LoadAllAttendance(this.batchId);
}

// Mark attendance for students
class MarkAttendance extends AttendanceEvent {
  final String batchId;
  final String date;
  final Map<String, bool> studentAttendance;
  final Map<String, String> studentNames;
  final String markedBy;
  final String markerName;
  final Map<String, String>? remarks;

  MarkAttendance({
    required this.batchId,
    required this.date,
    required this.studentAttendance,
    required this.studentNames,
    required this.markedBy,
    required this.markerName,
    this.remarks,
  });
}

// Load student statistics
class LoadStudentStats extends AttendanceEvent {
  final String batchId;
  final String studentId;
  final String studentName;

  LoadStudentStats({
    required this.batchId,
    required this.studentId,
    required this.studentName,
  });
}

// Load all students statistics
class LoadAllStudentsStats extends AttendanceEvent {
  final String batchId;
  final List<String> studentIds;
  final Map<String, String> studentNames;

  LoadAllStudentsStats({
    required this.batchId,
    required this.studentIds,
    required this.studentNames,
  });
}

// Load attendance sessions
class LoadAttendanceSessions extends AttendanceEvent {
  final String batchId;
  final int totalStudents;

  LoadAttendanceSessions({
    required this.batchId,
    required this.totalStudents,
  });
}

// Update single student attendance
class UpdateStudentAttendance extends AttendanceEvent {
  final String batchId;
  final String date;
  final String studentId;
  final bool present;
  final String? remarks;

  UpdateStudentAttendance({
    required this.batchId,
    required this.date,
    required this.studentId,
    required this.present,
    this.remarks,
  });
}

// Delete attendance for a date
class DeleteAttendance extends AttendanceEvent {
  final String batchId;
  final String date;

  DeleteAttendance({
    required this.batchId,
    required this.date,
  });
}

// Refresh attendance
class RefreshAttendance extends AttendanceEvent {}

// Load attendance records for a specific student
class LoadStudentAttendance extends AttendanceEvent {
  final String batchId;
  final String studentId;

  LoadStudentAttendance({
    required this.batchId,
    required this.studentId,
  });
}
