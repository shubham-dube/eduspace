import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecord {
  final String recordId;
  final String batchId;
  final String date; // Format: yyyy-MM-dd
  final String studentId;
  final String studentName;
  final bool present;
  final String markedBy;
  final String markerName;
  final DateTime timestamp;
  final String? remarks;

  AttendanceRecord({
    required this.recordId,
    required this.batchId,
    required this.date,
    required this.studentId,
    required this.studentName,
    required this.present,
    required this.markedBy,
    required this.markerName,
    required this.timestamp,
    this.remarks,
  });

  factory AttendanceRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceRecord(
      recordId: doc.id,
      batchId: data['batchId'] ?? '',
      date: data['date'] ?? '',
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      present: data['present'] ?? false,
      markedBy: data['markedBy'] ?? '',
      markerName: data['markerName'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      remarks: data['remarks'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'batchId': batchId,
      'date': date,
      'studentId': studentId,
      'studentName': studentName,
      'present': present,
      'markedBy': markedBy,
      'markerName': markerName,
      'timestamp': Timestamp.fromDate(timestamp),
      'remarks': remarks,
    };
  }
}

class AttendanceSession {
  final String date;
  final List<AttendanceRecord> records;
  final int totalStudents;
  final int presentCount;
  final int absentCount;
  final double attendancePercentage;

  AttendanceSession({
    required this.date,
    required this.records,
    required this.totalStudents,
  })  : presentCount = records.where((r) => r.present).length,
        absentCount = records.where((r) => !r.present).length,
        attendancePercentage = totalStudents > 0
            ? (records.where((r) => r.present).length / totalStudents) * 100
            : 0.0;

  bool get isFullAttendance => presentCount == totalStudents;
  bool get hasAbsences => absentCount > 0;
}

class StudentAttendanceStats {
  final String studentId;
  final String studentName;
  final int totalClasses;
  final int presentCount;
  final int absentCount;
  final double attendancePercentage;

  StudentAttendanceStats({
    required this.studentId,
    required this.studentName,
    required this.totalClasses,
    required this.presentCount,
  })  : absentCount = totalClasses - presentCount,
        attendancePercentage = totalClasses > 0
            ? (presentCount / totalClasses) * 100
            : 0.0;

  bool get isGoodAttendance => attendancePercentage >= 75;
  bool get isPoorAttendance => attendancePercentage < 50;

  String get attendanceGrade {
    if (attendancePercentage >= 90) return 'Excellent';
    if (attendancePercentage >= 75) return 'Good';
    if (attendancePercentage >= 50) return 'Average';
    return 'Poor';
  }
}

class BatchAttendanceOverview {
  final int totalSessions;
  final int totalStudents;
  final double averageAttendance;
  final List<StudentAttendanceStats> studentStats;
  final Map<String, AttendanceSession> sessionsByDate;

  BatchAttendanceOverview({
    required this.totalSessions,
    required this.totalStudents,
    required this.averageAttendance,
    required this.studentStats,
    required this.sessionsByDate,
  });
}