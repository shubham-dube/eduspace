import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

import '../models/batch_model.dart';

class BatchRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _batchesCollection = 'batches';

  // Generate unique batch code
  String _generateBatchCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)]).join();
  }

  // Create batch
  Future<Batch> createBatch({
    required String name,
    required String createdBy,
  }) async {
    try {
      final batchId = _firestore.collection(_batchesCollection).doc().id;
      final code = _generateBatchCode();

      final batch = Batch(
        batchId: batchId,
        name: name,
        code: code,
        createdBy: createdBy,
        teachers: [createdBy],
        students: [],
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(_batchesCollection)
          .doc(batchId)
          .set(batch.toJson());

      return batch;
    } catch (e) {
      throw Exception('Failed to create batch: $e');
    }
  }

  // Join batch by code
  Future<Batch> joinBatch({
    required String code,
    required String studentUid,
  }) async {
    try {
      // Find batch by code
      final querySnapshot = await _firestore
          .collection(_batchesCollection)
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception('Invalid batch code');
      }

      final doc = querySnapshot.docs.first;
      final batch = Batch.fromJson(doc.data());

      // Check if already a student
      if (batch.students.contains(studentUid)) {
        throw Exception('Already joined this batch');
      }

      // Add student
      await doc.reference.update({
        'students': FieldValue.arrayUnion([studentUid]),
      });

      return batch.copyWith(
        students: [...batch.students, studentUid],
      );
    } catch (e) {
      throw Exception('Failed to join batch: $e');
    }
  }

  Future<Batch?> getBatchByCode(String code) async {
    try {
      final querySnapshot = await _firestore
          .collection('batches')
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception('Batch not found with code: $code');
      }

      final doc = querySnapshot.docs.first;
      return Batch.fromJson({...doc.data(), 'id': doc.id});
    } catch (e) {
      throw Exception('Failed to get batch by code: $e');
    }
  }

  // Get batches where user is teacher
  Stream<List<Batch>> getTeacherBatches(String teacherUid) {
    return _firestore
        .collection(_batchesCollection)
        .where('teachers', arrayContains: teacherUid)
        // .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Batch.fromJson(doc.data()))
        .toList());
  }

  // Get batches where user is student
  Stream<List<Batch>> getStudentBatches(String studentUid) {
    return _firestore
        .collection(_batchesCollection)
        .where('students', arrayContains: studentUid)
        // .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Batch.fromJson(doc.data()))
        .toList());
  }

  // Get batch by ID
  Future<Batch?> getBatchById(String batchId) async {
    try {
      final doc = await _firestore
          .collection(_batchesCollection)
          .doc(batchId)
          .get();

      if (!doc.exists) return null;
      return Batch.fromJson(doc.data()!);
    } catch (e) {
      throw Exception('Failed to get batch: $e');
    }
  }

  // Stream batch by ID
  Stream<Batch?> streamBatch(String batchId) {
    return _firestore
        .collection(_batchesCollection)
        .doc(batchId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return Batch.fromJson(doc.data()!);
    });
  }

  // Delete batch (teacher only)
  Future<void> deleteBatch({required String batchId, required String teacherUid}) async {
    try {
      final batch = await getBatchById(batchId);
      if (batch == null) throw Exception('Batch not found');

      if (batch.createdBy != teacherUid) {
        throw Exception('Only creator can delete batch');
      }

      await _firestore.collection(_batchesCollection).doc(batchId).delete();
    } catch (e) {
      throw Exception('Failed to delete batch: $e');
    }
  }

  // Leave batch (student only)
  Future<void> leaveBatch({required String batchId, required String studentUid}) async {
    try {
      await _firestore.collection(_batchesCollection).doc(batchId).update({
        'students': FieldValue.arrayRemove([studentUid]),
      });
    } catch (e) {
      throw Exception('Failed to leave batch: $e');
    }
  }
}