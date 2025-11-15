part of 'announcement_bloc.dart';

abstract class AnnouncementState {}

class AnnouncementInitial extends AnnouncementState {}

class AnnouncementLoading extends AnnouncementState {}
class AnnouncementCreating extends AnnouncementState {}
class AnnouncementUpdating extends AnnouncementState {}
class AnnouncementDeleting extends AnnouncementState {}

class AnnouncementsLoaded extends AnnouncementState {
  final List<AnnouncementModel> announcements;
  final List<AnnouncementModel> pinnedAnnouncements;
  final List<AnnouncementModel> regularAnnouncements;

  AnnouncementsLoaded(this.announcements)
      : pinnedAnnouncements = announcements.where((a) => a.pinned).toList(),
        regularAnnouncements = announcements.where((a) => !a.pinned).toList();
}

class UnreadCountLoaded extends AnnouncementState {
  final int count;
  UnreadCountLoaded(this.count);
}

class AnnouncementCreated extends AnnouncementState {}
class AnnouncementUpdated extends AnnouncementState {}
class AnnouncementDeleted extends AnnouncementState {}
class AnnouncementMarkedAsRead extends AnnouncementState {}

class AnnouncementError extends AnnouncementState {
  final String message;
  AnnouncementError(this.message);
}

class AnnouncementCreationError extends AnnouncementState {
  final String message;
  AnnouncementCreationError(this.message);
}