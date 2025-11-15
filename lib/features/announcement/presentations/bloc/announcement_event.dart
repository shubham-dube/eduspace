part of 'announcement_bloc.dart';

abstract class AnnouncementEvent {}

class LoadAnnouncements extends AnnouncementEvent {
  final String batchId;
  LoadAnnouncements(this.batchId);
}

class CreateAnnouncement extends AnnouncementEvent {
  final String batchId;
  final String title;
  final String message;
  final AnnouncementPriority priority;
  final String createdBy;
  final String creatorName;
  final bool pinned;

  CreateAnnouncement({
    required this.batchId,
    required this.title,
    required this.message,
    required this.priority,
    required this.createdBy,
    required this.creatorName,
    this.pinned = false,
  });
}

class MarkAnnouncementAsRead extends AnnouncementEvent {
  final String announcementId;
  final String userId;

  MarkAnnouncementAsRead({
    required this.announcementId,
    required this.userId,
  });
}

class TogglePin extends AnnouncementEvent {
  final String announcementId;
  final bool pinned;

  TogglePin({
    required this.announcementId,
    required this.pinned,
  });
}

class UpdateAnnouncement extends AnnouncementEvent {
  final String announcementId;
  final String title;
  final String message;
  final AnnouncementPriority priority;

  UpdateAnnouncement({
    required this.announcementId,
    required this.title,
    required this.message,
    required this.priority,
  });
}

class DeleteAnnouncement extends AnnouncementEvent {
  final String announcementId;
  DeleteAnnouncement(this.announcementId);
}

class LoadUnreadCount extends AnnouncementEvent {
  final String batchId;
  final String userId;

  LoadUnreadCount({
    required this.batchId,
    required this.userId,
  });
}

class RefreshAnnouncements extends AnnouncementEvent {}