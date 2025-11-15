import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement_model.dart';

class AnnouncementRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create announcement
  Future<void> createAnnouncement({
    required String batchId,
    required String title,
    required String message,
    required AnnouncementPriority priority,
    required String createdBy,
    required String creatorName,
    bool pinned = false,
  }) async {
    try {
      final announcement = AnnouncementModel(
        announcementId: '',
        batchId: batchId,
        title: title,
        message: message,
        priority: priority,
        createdBy: createdBy,
        creatorName: creatorName,
        createdAt: DateTime.now(),
        pinned: pinned,
      );

      await _firestore.collection('announcements').add(announcement.toFirestore());
    } catch (e) {
      throw Exception('Failed to create announcement: $e');
    }
  }

  // Get announcements stream for a batch
  Stream<List<AnnouncementModel>> getAnnouncementsStream(String batchId) {
    return _firestore
        .collection('announcements')
        .where('batchId', isEqualTo: batchId)
        .orderBy('pinned', descending: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => AnnouncementModel.fromFirestore(doc))
        .toList());
  }

  // Get single announcement
  Future<AnnouncementModel> getAnnouncement(String announcementId) async {
    try {
      final doc = await _firestore
          .collection('announcements')
          .doc(announcementId)
          .get();

      if (!doc.exists) {
        throw Exception('Announcement not found');
      }

      return AnnouncementModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get announcement: $e');
    }
  }

  // Mark announcement as read
  Future<void> markAsRead(String announcementId, String userId) async {
    try {
      await _firestore.collection('announcements').doc(announcementId).update({
        'readBy': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw Exception('Failed to mark as read: $e');
    }
  }

  // Toggle pin status
  Future<void> togglePin(String announcementId, bool pinned) async {
    try {
      await _firestore.collection('announcements').doc(announcementId).update({
        'pinned': pinned,
      });
    } catch (e) {
      throw Exception('Failed to toggle pin: $e');
    }
  }

  // Update announcement
  Future<void> updateAnnouncement({
    required String announcementId,
    required String title,
    required String message,
    required AnnouncementPriority priority,
  }) async {
    try {
      await _firestore.collection('announcements').doc(announcementId).update({
        'title': title,
        'message': message,
        'priority': priority.name,
      });
    } catch (e) {
      throw Exception('Failed to update announcement: $e');
    }
  }

  // Delete announcement
  Future<void> deleteAnnouncement(String announcementId) async {
    try {
      await _firestore.collection('announcements').doc(announcementId).delete();
    } catch (e) {
      throw Exception('Failed to delete announcement: $e');
    }
  }

  // Get unread count for user
  Future<int> getUnreadCount(String batchId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection('announcements')
          .where('batchId', isEqualTo: batchId)
          .get();

      final announcements = snapshot.docs
          .map((doc) => AnnouncementModel.fromFirestore(doc))
          .toList();

      return announcements.where((a) => !a.isReadBy(userId)).length;
    } catch (e) {
      throw Exception('Failed to get unread count: $e');
    }
  }

  // Get announcements by priority
  Future<List<AnnouncementModel>> getAnnouncementsByPriority(
      String batchId,
      AnnouncementPriority priority,
      ) async {
    try {
      final snapshot = await _firestore
          .collection('announcements')
          .where('batchId', isEqualTo: batchId)
          .where('priority', isEqualTo: priority.name)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AnnouncementModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get announcements by priority: $e');
    }
  }

  // Get pinned announcements
  Future<List<AnnouncementModel>> getPinnedAnnouncements(String batchId) async {
    try {
      final snapshot = await _firestore
          .collection('announcements')
          .where('batchId', isEqualTo: batchId)
          .where('pinned', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AnnouncementModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pinned announcements: $e');
    }
  }
}