import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mark attendance for students
  Future<void> markAttendance({
    required String batchId,
    required String date,
    required Map<String, bool> studentAttendance, // studentId: present
    required Map<String, String> studentNames, // studentId: name
    required String markedBy,
    required String markerName,
    Map<String, String>? remarks, // studentId: remark
  }) async {
    try {
      final batch = _firestore.batch();
      final timestamp = DateTime.now();

      for (var entry in studentAttendance.entries) {
        final studentId = entry.key;
        final present = entry.value;
        final studentName = studentNames[studentId] ?? '';
        final remark = remarks?[studentId];

        final record = AttendanceRecord(
          recordId: '$date-$studentId',
          batchId: batchId,
          date: date,
          studentId: studentId,
          studentName: studentName,
          present: present,
          markedBy: markedBy,
          markerName: markerName,
          timestamp: timestamp,
          remarks: remark,
        );

        final docRef = _firestore
            .collection('attendance')
            .doc(batchId)
            .collection('records')
            .doc('$date-$studentId');

        batch.set(docRef, record.toFirestore());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark attendance: $e');
    }
  }

  // Get attendance for a specific date
  Future<List<AttendanceRecord>> getAttendanceByDate(
      String batchId,
      String date,
      ) async {
    try {
      final snapshot = await _firestore
          .collection('attendance')
          .doc(batchId)
          .collection('records')
          .where('date', isEqualTo: date)
          .get();

      return snapshot.docs
          .map((doc) => AttendanceRecord.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get attendance: $e');
    }
  }

  // Get all attendance records for a batch (stream)
  Stream<List<AttendanceRecord>> getAttendanceStream(String batchId) {
    return _firestore
        .collection('attendance')
        .doc(batchId)
        .collection('records')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => AttendanceRecord.fromFirestore(doc))
        .toList());
  }

  // Get attendance records for date range
  Future<List<AttendanceRecord>> getAttendanceByDateRange(
      String batchId,
      DateTime startDate,
      DateTime endDate,
      ) async {
    try {
      final startStr = DateFormat('yyyy-MM-dd').format(startDate);
      final endStr = DateFormat('yyyy-MM-dd').format(endDate);

      final snapshot = await _firestore
          .collection('attendance')
          .doc(batchId)
          .collection('records')
          .where('date', isGreaterThanOrEqualTo: startStr)
          .where('date', isLessThanOrEqualTo: endStr)
          .get();

      return snapshot.docs
          .map((doc) => AttendanceRecord.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get attendance range: $e');
    }
  }

  // Get student's attendance history
  Future<List<AttendanceRecord>> getStudentAttendance(
      String batchId,
      String studentId,
      ) async {
    try {
      final snapshot = await _firestore
          .collection('attendance')
          .doc(batchId)
          .collection('records')
          .where('studentId', isEqualTo: studentId)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AttendanceRecord.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get student attendance: $e');
    }
  }

  // Calculate student attendance statistics
  Future<StudentAttendanceStats> getStudentStats(
      String batchId,
      String studentId,
      String studentName,
      ) async {
    try {
      final records = await getStudentAttendance(batchId, studentId);

      // Get unique dates
      final uniqueDates = records.map((r) => r.date).toSet().toList();
      final totalClasses = uniqueDates.length;
      final presentCount = records.where((r) => r.present).length;

      return StudentAttendanceStats(
        studentId: studentId,
        studentName: studentName,
        totalClasses: totalClasses,
        presentCount: presentCount,
      );
    } catch (e) {
      throw Exception('Failed to calculate stats: $e');
    }
  }

  // Get all students' attendance statistics
  Future<List<StudentAttendanceStats>> getAllStudentsStats(
      String batchId,
      List<String> studentIds,
      Map<String, String> studentNames,
      ) async {
    try {
      final statsList = <StudentAttendanceStats>[];

      for (var studentId in studentIds) {
        final studentName = studentNames[studentId] ?? '';
        final stats = await getStudentStats(batchId, studentId, studentName);
        statsList.add(stats);
      }

      // Sort by attendance percentage (descending)
      statsList.sort((a, b) =>
          b.attendancePercentage.compareTo(a.attendancePercentage));

      return statsList;
    } catch (e) {
      throw Exception('Failed to get all stats: $e');
    }
  }

  // Get attendance sessions grouped by date
  Future<Map<String, AttendanceSession>> getAttendanceSessions(
      String batchId,
      int totalStudents,
      ) async {
    try {
      final snapshot = await _firestore
          .collection('attendance')
          .doc(batchId)
          .collection('records')
          .get();

      final records = snapshot.docs
          .map((doc) => AttendanceRecord.fromFirestore(doc))
          .toList();

      // Group by date
      final sessionMap = <String, List<AttendanceRecord>>{};
      for (var record in records) {
        sessionMap.putIfAbsent(record.date, () => []);
        sessionMap[record.date]!.add(record);
      }

      // Convert to AttendanceSession objects
      final sessions = <String, AttendanceSession>{};
      sessionMap.forEach((date, records) {
        sessions[date] = AttendanceSession(
          date: date,
          records: records,
          totalStudents: totalStudents,
        );
      });

      return sessions;
    } catch (e) {
      throw Exception('Failed to get sessions: $e');
    }
  }

  // Delete attendance for a specific date
  Future<void> deleteAttendance(String batchId, String date) async {
    try {
      final snapshot = await _firestore
          .collection('attendance')
          .doc(batchId)
          .collection('records')
          .where('date', isEqualTo: date)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete attendance: $e');
    }
  }

  // Update single student attendance
  Future<void> updateStudentAttendance({
    required String batchId,
    required String date,
    required String studentId,
    required bool present,
    String? remarks,
  }) async {
    try {
      await _firestore
          .collection('attendance')
          .doc(batchId)
          .collection('records')
          .doc('$date-$studentId')
          .update({
        'present': present,
        'remarks': remarks,
        'timestamp': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update attendance: $e');
    }
  }


}