import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/home_stats.dart';

class HomeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get teacher stats
  Future<HomeStats> getTeacherStats(String teacherUid) async {
    try {
      // Get all batches where user is teacher
      final batchesSnapshot = await _firestore
          .collection('batches')
          .where('teachers', arrayContains: teacherUid)
          .get();

      final batches = batchesSnapshot.docs;
      final activeBatches = batches.length;

      // Count total unique students across all batches
      final allStudents = <String>{};
      for (var doc in batches) {
        final students = List<String>.from(doc.data()['students'] ?? []);
        allStudents.addAll(students);
      }

      return HomeStats(
        totalStudents: allStudents.length,
        activeBatches: activeBatches,
      );
    } catch (e) {
      throw Exception('Failed to get teacher stats: $e');
    }
  }

  // Get student stats
  Future<HomeStats> getStudentStats(String studentUid) async {
    try {
      // Get all batches where user is student
      final batchesSnapshot = await _firestore
          .collection('batches')
          .where('students', arrayContains: studentUid)
          .get();

      final activeBatches = batchesSnapshot.docs.length;

      // Count pending homework (across all batches)
      int pendingHomework = 0;
      for (var batchDoc in batchesSnapshot.docs) {
        final batchId = batchDoc.id;

        // Get all homework for this batch
        final homeworkSnapshot = await _firestore
            .collection('homework')
            .where('batchId', isEqualTo: batchId)
            .get();

        // Check which ones are not submitted
        for (var hwDoc in homeworkSnapshot.docs) {
          final submissionDoc = await _firestore
              .collection('homework')
              .doc(hwDoc.id)
              .collection('submissions')
              .doc(studentUid)
              .get();

          if (!submissionDoc.exists) {
            pendingHomework++;
          }
        }
      }

      // Count pending tests
      int pendingTests = 0;
      for (var batchDoc in batchesSnapshot.docs) {
        final batchId = batchDoc.id;

        final testsSnapshot = await _firestore
            .collection('tests')
            .where('batchId', isEqualTo: batchId)
            .get();

        for (var testDoc in testsSnapshot.docs) {
          final submissionDoc = await _firestore
              .collection('tests')
              .doc(testDoc.id)
              .collection('submissions')
              .doc(studentUid)
              .get();

          if (!submissionDoc.exists) {
            pendingTests++;
          }
        }
      }

      return HomeStats(
        activeBatches: activeBatches,
        pendingHomework: pendingHomework,
        pendingTests: pendingTests,
      );
    } catch (e) {
      throw Exception('Failed to get student stats: $e');
    }
  }
}