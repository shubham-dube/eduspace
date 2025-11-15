import 'package:cloud_firestore/cloud_firestore.dart';

class AnnouncementModel {
  final String announcementId;
  final String batchId;
  final String title;
  final String message;
  final AnnouncementPriority priority;
  final String createdBy;
  final String creatorName;
  final DateTime createdAt;
  final bool pinned;
  final List<String> readBy; // List of user IDs who read it

  AnnouncementModel({
    required this.announcementId,
    required this.batchId,
    required this.title,
    required this.message,
    required this.priority,
    required this.createdBy,
    required this.creatorName,
    required this.createdAt,
    this.pinned = false,
    this.readBy = const [],
  });

  factory AnnouncementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AnnouncementModel(
      announcementId: doc.id,
      batchId: data['batchId'] ?? '',
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      priority: AnnouncementPriority.values.firstWhere(
            (e) => e.name == (data['priority'] ?? 'normal'),
        orElse: () => AnnouncementPriority.normal,
      ),
      createdBy: data['createdBy'] ?? '',
      creatorName: data['creatorName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      pinned: data['pinned'] ?? false,
      readBy: List<String>.from(data['readBy'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'batchId': batchId,
      'title': title,
      'message': message,
      'priority': priority.name,
      'createdBy': createdBy,
      'creatorName': creatorName,
      'createdAt': Timestamp.fromDate(createdAt),
      'pinned': pinned,
      'readBy': readBy,
    };
  }

  // Check if user has read the announcement
  bool isReadBy(String userId) => readBy.contains(userId);

  // Check if announcement is recent (within 24 hours)
  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    return difference.inHours < 24;
  }

  // Get priority icon
  String get priorityIcon {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return '🔴';
      case AnnouncementPriority.important:
        return '🟡';
      case AnnouncementPriority.normal:
        return '🔵';
    }
  }

  // Get priority label
  String get priorityLabel {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return 'Urgent';
      case AnnouncementPriority.important:
        return 'Important';
      case AnnouncementPriority.normal:
        return 'Normal';
    }
  }

  // Copy with method
  AnnouncementModel copyWith({
    bool? pinned,
    List<String>? readBy,
  }) {
    return AnnouncementModel(
      announcementId: announcementId,
      batchId: batchId,
      title: title,
      message: message,
      priority: priority,
      createdBy: createdBy,
      creatorName: creatorName,
      createdAt: createdAt,
      pinned: pinned ?? this.pinned,
      readBy: readBy ?? this.readBy,
    );
  }
}

enum AnnouncementPriority {
  normal,
  important,
  urgent,
}