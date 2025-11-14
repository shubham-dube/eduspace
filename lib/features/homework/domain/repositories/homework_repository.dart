import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import '../models/homework_model.dart';

class HomeworkRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create homework
  Future<void> createHomework({
    required String batchId,
    required String title,
    required String description,
    required DateTime dueDate,
    required String createdBy,
    required String creatorName,
    PlatformFile? attachmentFile,
  }) async {
    try {
      String? fileUrl;
      String? fileName;

      // Upload attachment if provided
      if (attachmentFile != null) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final filePath =
            'homework/$batchId/$timestamp-${attachmentFile.name}';

        final response = await _supabase.storage
            .from('homework_submissions')
            .uploadBinary(
          filePath,
          attachmentFile.bytes!,
          fileOptions: FileOptions(
            contentType: attachmentFile.extension != null
                ? _getContentType(attachmentFile.extension!)
                : 'application/octet-stream',
          ),
        );

        fileUrl = _supabase.storage
            .from('homework_submissions')
            .getPublicUrl(filePath);
        fileName = attachmentFile.name;
      }

      // Create homework document
      final homework = HomeworkModel(
        homeworkId: '',
        batchId: batchId,
        title: title,
        description: description,
        dueDate: dueDate,
        fileUrl: fileUrl,
        fileName: fileName,
        createdBy: createdBy,
        creatorName: creatorName,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('homework').add(homework.toFirestore());
    } catch (e) {
      throw Exception('Failed to create homework: $e');
    }
  }

  // Get homework stream for a batch
  Stream<List<HomeworkModel>> getHomeworkStream(String batchId) {
    return _firestore
        .collection('homework')
        .where('batchId', isEqualTo: batchId)
        // .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => HomeworkModel.fromFirestore(doc))
        .toList());
  }

  // Get single homework
  Future<HomeworkModel> getHomework(String homeworkId) async {
    try {
      final doc = await _firestore.collection('homework').doc(homeworkId).get();
      if (!doc.exists) {
        throw Exception('Homework not found');
      }
      return HomeworkModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get homework: $e');
    }
  }

  // Submit homework
  Future<void> submitHomework({
    required String homeworkId,
    required String studentId,
    required String studentName,
    required PlatformFile file,
  }) async {
    try {
      // Upload file to Supabase
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath =
          'homework/$homeworkId/$studentId/$timestamp-${file.name}';

      await _supabase.storage.from('homework_submissions').uploadBinary(
        filePath,
        file.bytes!,
        fileOptions: FileOptions(
          contentType: file.extension != null
              ? _getContentType(file.extension!)
              : 'application/octet-stream',
        ),
      );

      final fileUrl =
      _supabase.storage.from('homework_submissions').getPublicUrl(filePath);

      // Create submission document
      final submission = HomeworkSubmission(
        submissionId: studentId,
        homeworkId: homeworkId,
        studentId: studentId,
        studentName: studentName,
        fileUrl: fileUrl,
        fileName: file.name,
        submittedAt: DateTime.now(),
      );

      await _firestore
          .collection('homework')
          .doc(homeworkId)
          .collection('submissions')
          .doc(studentId)
          .set(submission.toFirestore());
    } catch (e) {
      throw Exception('Failed to submit homework: $e');
    }
  }

  // Get submission for a student
  Future<HomeworkSubmission?> getSubmission(
      String homeworkId, String studentId) async {
    try {
      final doc = await _firestore
          .collection('homework')
          .doc(homeworkId)
          .collection('submissions')
          .doc(studentId)
          .get();

      if (!doc.exists) return null;
      return HomeworkSubmission.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get submission: $e');
    }
  }

  // Get all submissions for a homework
  Stream<List<HomeworkSubmission>> getSubmissionsStream(String homeworkId) {
    return _firestore
        .collection('homework')
        .doc(homeworkId)
        .collection('submissions')
        // .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => HomeworkSubmission.fromFirestore(doc))
        .toList());
  }

  // Update submission (add feedback/score)
  Future<void> updateSubmission({
    required String homeworkId,
    required String studentId,
    String? feedback,
    int? score,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (feedback != null) updateData['feedback'] = feedback;
      if (score != null) updateData['score'] = score;

      await _firestore
          .collection('homework')
          .doc(homeworkId)
          .collection('submissions')
          .doc(studentId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update submission: $e');
    }
  }

  // Delete homework
  Future<void> deleteHomework(String homeworkId) async {
    try {
      // Get all submissions first
      final submissions = await _firestore
          .collection('homework')
          .doc(homeworkId)
          .collection('submissions')
          .get();

      // Delete all submissions
      for (var doc in submissions.docs) {
        await doc.reference.delete();
      }

      // Delete homework document
      await _firestore.collection('homework').doc(homeworkId).delete();
    } catch (e) {
      throw Exception('Failed to delete homework: $e');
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