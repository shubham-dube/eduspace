part of 'attendance_bloc.dart';

abstract class AttendanceState {}

// Initial state
class AttendanceInitial extends AttendanceState {}

// Loading states
class AttendanceLoading extends AttendanceState {}
class StudentAttendanceLoading extends AttendanceState {}
class AttendanceStatsLoading extends AttendanceState {}
class AttendanceMarking extends AttendanceState {}
class AttendanceUpdating extends AttendanceState {}
class AttendanceDeleting extends AttendanceState {}
class StatsLoading extends AttendanceState {}
class SessionsLoading extends AttendanceState {}

// Loaded states
class AttendanceByDateLoaded extends AttendanceState {
  final List<AttendanceRecord> records;
  final String date;

  AttendanceByDateLoaded({
    required this.records,
    required this.date,
  });
}

class AllAttendanceLoaded extends AttendanceState {
  final List<AttendanceRecord> records;
  AllAttendanceLoaded(this.records);
}

class StudentStatsLoaded extends AttendanceState {
  final StudentAttendanceStats stats;
  StudentStatsLoaded(this.stats);
}

class AllStudentsStatsLoaded extends AttendanceState {
  final List<StudentAttendanceStats> stats;
  AllStudentsStatsLoaded(this.stats);
}

class AttendanceSessionsLoaded extends AttendanceState {
  final Map<String, AttendanceSession> sessions;
  final List<String> dates; // Sorted dates

  AttendanceSessionsLoaded({
    required this.sessions,
    required this.dates,
  });
}

// Success states
class AttendanceMarked extends AttendanceState {}
class AttendanceUpdated extends AttendanceState {}
class AttendanceDeleted extends AttendanceState {}

// Error state
class AttendanceError extends AttendanceState {
  final String message;
  AttendanceError(this.message);
}

class AttendanceMarkError extends AttendanceState {
  final String message;
  AttendanceMarkError(this.message);
}


class AttendanceSessionsLoadError extends AttendanceState {
  final String message;
  AttendanceSessionsLoadError(this.message);
}

class AttendanceStatsLoadError extends AttendanceState {
  final String message;
  AttendanceStatsLoadError(this.message);
}

class StudentAttendanceLoadError extends AttendanceState {
  final String message;
  StudentAttendanceLoadError(this.message);
}

// Single student attendance loaded
class StudentAttendanceLoaded extends AttendanceState {
  final List<AttendanceRecord> records;
  final StudentAttendanceStats stats;

  StudentAttendanceLoaded({
    required this.records,
    required this.stats,
  });
}
