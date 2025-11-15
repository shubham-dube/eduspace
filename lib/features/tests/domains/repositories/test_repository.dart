import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import '../models/test_model.dart';

class TestRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create test
  Future<void> createTest({
    required String batchId,
    required String title,
    required String type,
    required String description,
    required DateTime scheduledDate,
    required int totalMarks,
    required int duration,
    required String createdBy,
    required String creatorName,
    PlatformFile? questionPaper,
  }) async {
    try {
      String? fileUrl;
      String? fileName;

      // Upload question paper if provided
      if (questionPaper != null) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final filePath = 'tests/$batchId/$timestamp-${questionPaper.name}';

        await _supabase.storage.from('test_files').uploadBinary(
          filePath,
          questionPaper.bytes!,
          fileOptions: FileOptions(
            contentType: questionPaper.extension != null
                ? _getContentType(questionPaper.extension!)
                : 'application/octet-stream',
          ),
        );

        fileUrl = _supabase.storage.from('test_files').getPublicUrl(filePath);
        fileName = questionPaper.name;
      }

      // Create test document
      final test = TestModel(
        testId: '',
        batchId: batchId,
        title: title,
        type: type,
        description: description,
        scheduledDate: scheduledDate,
        totalMarks: totalMarks,
        duration: duration,
        fileUrl: fileUrl,
        fileName: fileName,
        createdBy: createdBy,
        creatorName: creatorName,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('tests').add(test.toFirestore());
    } catch (e) {
      throw Exception('Failed to create test: $e');
    }
  }

  // Get tests stream for a batch
  Stream<List<TestModel>> getTestsStream(String batchId) {
    return _firestore
        .collection('tests')
        .where('batchId', isEqualTo: batchId)
        // .orderBy('scheduledDate', descending: false)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TestModel.fromFirestore(doc)).toList());
  }

  // Get single test
  Future<TestModel> getTest(String testId) async {
    try {
      final doc = await _firestore.collection('tests').doc(testId).get();
      if (!doc.exists) {
        throw Exception('Test not found');
      }
      return TestModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get test: $e');
    }
  }

  // Submit test
  Future<void> submitTest({
    required String testId,
    required String studentId,
    required String studentName,
    required PlatformFile file,
  }) async {
    try {
      // Upload answer sheet to Supabase
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = 'tests/$testId/$studentId/$timestamp-${file.name}';

      await _supabase.storage.from('test_files').uploadBinary(
        filePath,
        file.bytes!,
        fileOptions: FileOptions(
          contentType: file.extension != null
              ? _getContentType(file.extension!)
              : 'application/octet-stream',
        ),
      );

      final fileUrl =
      _supabase.storage.from('test_files').getPublicUrl(filePath);

      // Create submission document
      final submission = TestSubmission(
        submissionId: studentId,
        testId: testId,
        studentId: studentId,
        studentName: studentName,
        fileUrl: fileUrl,
        fileName: file.name,
        submittedAt: DateTime.now(),
      );

      await _firestore
          .collection('tests')
          .doc(testId)
          .collection('submissions')
          .doc(studentId)
          .set(submission.toFirestore());
    } catch (e) {
      throw Exception('Failed to submit test: $e');
    }
  }

  // Get submission for a student
  Future<TestSubmission?> getSubmission(
      String testId, String studentId) async {
    try {
      final doc = await _firestore
          .collection('tests')
          .doc(testId)
          .collection('submissions')
          .doc(studentId)
          .get();

      if (!doc.exists) return null;
      return TestSubmission.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get submission: $e');
    }
  }

  // Get all submissions for a test
  Stream<List<TestSubmission>> getSubmissionsStream(String testId) {
    return _firestore
        .collection('tests')
        .doc(testId)
        .collection('submissions')
        // .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => TestSubmission.fromFirestore(doc))
        .toList());
  }

  // Update submission (add score/feedback/grade)
  Future<void> updateSubmission({
    required String testId,
    required String studentId,
    int? score,
    String? feedback,
    String? grade,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (score != null) updateData['score'] = score;
      if (feedback != null) updateData['feedback'] = feedback;
      if (grade != null) updateData['grade'] = grade;

      await _firestore
          .collection('tests')
          .doc(testId)
          .collection('submissions')
          .doc(studentId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update submission: $e');
    }
  }

  // Delete test
  Future<void> deleteTest(String testId) async {
    try {
      // Get all submissions first
      final submissions = await _firestore
          .collection('tests')
          .doc(testId)
          .collection('submissions')
          .get();

      // Delete all submissions
      for (var doc in submissions.docs) {
        await doc.reference.delete();
      }

      // Delete test document
      await _firestore.collection('tests').doc(testId).delete();
    } catch (e) {
      throw Exception('Failed to delete test: $e');
    }
  }

  // Get test statistics
  Future<Map<String, dynamic>> getTestStatistics(String testId) async {
    try {
      final submissions = await _firestore
          .collection('tests')
          .doc(testId)
          .collection('submissions')
          .get();

      final gradedSubmissions =
      submissions.docs.where((doc) => doc.data()['score'] != null).toList();

      if (gradedSubmissions.isEmpty) {
        return {
          'totalSubmissions': submissions.docs.length,
          'gradedSubmissions': 0,
          'averageScore': 0.0,
          'highestScore': 0,
          'lowestScore': 0,
        };
      }

      final scores =
      gradedSubmissions.map((doc) => doc.data()['score'] as int).toList();

      return {
        'totalSubmissions': submissions.docs.length,
        'gradedSubmissions': gradedSubmissions.length,
        'averageScore': scores.reduce((a, b) => a + b) / scores.length,
        'highestScore': scores.reduce((a, b) => a > b ? a : b),
        'lowestScore': scores.reduce((a, b) => a < b ? a : b),
      };
    } catch (e) {
      throw Exception('Failed to get statistics: $e');
    }
  }

  // Helper method to get content type
  String _getContentType(String extension) {
    final ext = extension.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'txt':
        return 'text/plain';
      default:
        return 'application/octet-stream';
    }
  }
}