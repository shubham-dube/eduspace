import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domains/models/attendance_model.dart';
import '../../domains/repositories/attendance_repository.dart';
part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository _repository;
  StreamSubscription? _attendanceSubscription;

  AttendanceBloc(this._repository) : super(AttendanceInitial()) {
    on<LoadAttendanceByDate>(_onLoadAttendanceByDate);
    on<LoadAllAttendance>(_onLoadAllAttendance);
    on<MarkAttendance>(_onMarkAttendance);
    on<LoadStudentStats>(_onLoadStudentStats);
    on<LoadAllStudentsStats>(_onLoadAllStudentsStats);
    on<LoadAttendanceSessions>(_onLoadAttendanceSessions);
    on<UpdateStudentAttendance>(_onUpdateStudentAttendance);
    on<LoadStudentAttendance>(_onLoadStudentAttendance);
    on<DeleteAttendance>(_onDeleteAttendance);
    on<RefreshAttendance>(_onRefreshAttendance);
  }

  // Load attendance by date
  Future<void> _onLoadAttendanceByDate(
      LoadAttendanceByDate event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceLoading());
    try {
      final records = await _repository.getAttendanceByDate(
        event.batchId,
        event.date,
      );
      emit(AttendanceByDateLoaded(records: records, date: event.date));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  // Load all attendance
  Future<void> _onLoadAllAttendance(
      LoadAllAttendance event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceLoading());
    try {
      await _attendanceSubscription?.cancel();
      _attendanceSubscription = _repository
          .getAttendanceStream(event.batchId)
          .listen((records) {
        add(RefreshAttendance());
        if (!isClosed) {
          emit(AllAttendanceLoaded(records));
        }
      });
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  // Mark attendance
  Future<void> _onMarkAttendance(
      MarkAttendance event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceMarking());
    try {
      await _repository.markAttendance(
        batchId: event.batchId,
        date: event.date,
        studentAttendance: event.studentAttendance,
        studentNames: event.studentNames,
        markedBy: event.markedBy,
        markerName: event.markerName,
        remarks: event.remarks,
      );
      emit(AttendanceMarked());
    } catch (e) {
      emit(AttendanceMarkError(e.toString()));
    }
  }

  // Load student stats
  Future<void> _onLoadStudentStats(
      LoadStudentStats event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceStatsLoading());
    try {
      final stats = await _repository.getStudentStats(
        event.batchId,
        event.studentId,
        event.studentName,
      );
      emit(StudentStatsLoaded(stats));
    } catch (e) {
      emit(AttendanceStatsLoadError(e.toString()));
    }
  }

  // Load all students stats
  Future<void> _onLoadAllStudentsStats(
      LoadAllStudentsStats event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(StatsLoading());
    try {
      final stats = await _repository.getAllStudentsStats(
        event.batchId,
        event.studentIds,
        event.studentNames,
      );
      emit(AllStudentsStatsLoaded(stats));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  // Load attendance sessions
  Future<void> _onLoadAttendanceSessions(
      LoadAttendanceSessions event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(SessionsLoading());
    try {
      final sessions = await _repository.getAttendanceSessions(
        event.batchId,
        event.totalStudents,
      );

      // Sort dates in descending order
      final sortedDates = sessions.keys.toList()
        ..sort((a, b) => b.compareTo(a));

      emit(AttendanceSessionsLoaded(
        sessions: sessions,
        dates: sortedDates,
      ));
    } catch (e) {
      emit(AttendanceSessionsLoadError(e.toString()));
    }
  }

  // Update student attendance
  Future<void> _onUpdateStudentAttendance(
      UpdateStudentAttendance event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceUpdating());
    try {
      await _repository.updateStudentAttendance(
        batchId: event.batchId,
        date: event.date,
        studentId: event.studentId,
        present: event.present,
        remarks: event.remarks,
      );
      emit(AttendanceUpdated());
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  Future<void> _onLoadStudentAttendance(
      LoadStudentAttendance event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceUpdating());
    try {
      final stats = await _repository.getStudentStats(
        event.batchId,
        event.studentId,
        "Student",
      );
      final attendanceRecords = await _repository.getStudentAttendance(
        event.batchId,
        event.studentId
      );
      emit(StudentAttendanceLoaded(records:attendanceRecords, stats: stats ));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  // Delete attendance
  Future<void> _onDeleteAttendance(
      DeleteAttendance event,
      Emitter<AttendanceState> emit,
      ) async {
    emit(AttendanceDeleting());
    try {
      await _repository.deleteAttendance(event.batchId, event.date);
      emit(AttendanceDeleted());
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  // Refresh attendance
  Future<void> _onRefreshAttendance(
      RefreshAttendance event,
      Emitter<AttendanceState> emit,
      ) async {
    // This is handled by stream updates
  }

  @override
  Future<void> close() {
    _attendanceSubscription?.cancel();
    return super.close();
  }
}