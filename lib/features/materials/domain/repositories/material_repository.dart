// lib/features/materials/domain/repositories/material_repository.dart

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/material_model.dart';
import '../services/supabase_storage_service.dart';

class MaterialRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseStorageService _storageService = SupabaseStorageService();

  /// Upload material
  Future<Material> uploadMaterial({
    required String batchId,
    required String title,
    String? description,
    required File file,
    required String fileName,
    required String uploadedBy,
    required String uploaderName,
  }) async {
    try {
      // Get file info
      final fileSize = await file.length();
      final fileType = fileName.split('.').last;

      // Upload to Supabase
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final storagePath = 'batches/$batchId/materials/$timestamp-$fileName';
      final fileUrl = await _storageService.uploadFile(
        file: file,
        bucket: 'materials',
        path: storagePath,
      );

      // Create material document
      final materialData = {
        'batchId': batchId,
        'title': title,
        'description': description,
        'fileName': fileName,
        'fileUrl': fileUrl,
        'fileType': fileType,
        'fileSize': fileSize,
        'uploadedBy': uploadedBy,
        'uploaderName': uploaderName,
        'uploadedAt': FieldValue.serverTimestamp(),
        'storagePath': storagePath,
      };

      final docRef = await _firestore.collection('materials').add(materialData);
      final doc = await docRef.get();

      return Material.fromJson({
        ...doc.data()!,
        'id': doc.id,
        'uploadedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to upload material: $e');
    }
  }

  /// Get materials for a batch (Stream)
  Stream<List<Material>> getMaterialsStream(String batchId) {
    return _firestore
        .collection('materials')
        .where('batchId', isEqualTo: batchId)
        // .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Material.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    });
  }

  /// Get materials for a batch (Future)
  Future<List<Material>> getMaterials(String batchId) async {
    try {
      final querySnapshot = await _firestore
          .collection('materials')
          .where('batchId', isEqualTo: batchId)
          // .orderBy('uploadedAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return Material.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    } catch (e) {
      throw Exception('Failed to get materials: $e');
    }
  }

  /// Delete material
  Future<void> deleteMaterial({
    required String materialId,
    required String uploadedBy,
    required String currentUserId,
  }) async {
    try {
      // Check if user is the uploader
      if (uploadedBy != currentUserId) {
        throw Exception('Only the uploader can delete this material');
      }

      // Get material document
      final doc = await _firestore.collection('materials').doc(materialId).get();
      if (!doc.exists) {
        throw Exception('Material not found');
      }

      final storagePath = doc.data()?['storagePath'] as String?;

      // Delete from Supabase
      if (storagePath != null) {
        await _storageService.deleteFile(
          bucket: 'materials',
          path: storagePath,
        );
      }

      // Delete from Firestore
      await _firestore.collection('materials').doc(materialId).delete();
    } catch (e) {
      throw Exception('Failed to delete material: $e');
    }
  }

  /// Get material by ID
  Future<Material?> getMaterialById(String materialId) async {
    try {
      final doc = await _firestore.collection('materials').doc(materialId).get();
      if (!doc.exists) return null;

      return Material.fromJson({...doc.data()!, 'id': doc.id});
    } catch (e) {
      throw Exception('Failed to get material: $e');
    }
  }
}