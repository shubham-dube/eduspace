import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domains/models/announcement_model.dart';
import '../../domains/repositories/announcement_repository.dart';
part 'announcement_event.dart';
part 'announcement_state.dart';

class AnnouncementBloc extends Bloc<AnnouncementEvent, AnnouncementState> {
  final AnnouncementRepository _repository;
  StreamSubscription? _announcementsSubscription;

  AnnouncementBloc(this._repository) : super(AnnouncementInitial()) {
    on<LoadAnnouncements>(_onLoadAnnouncements);
    on<CreateAnnouncement>(_onCreateAnnouncement);
    on<MarkAnnouncementAsRead>(_onMarkAsRead);
    on<TogglePin>(_onTogglePin);
    on<UpdateAnnouncement>(_onUpdateAnnouncement);
    on<DeleteAnnouncement>(_onDeleteAnnouncement);
    on<LoadUnreadCount>(_onLoadUnreadCount);
    on<RefreshAnnouncements>(_onRefreshAnnouncements);
  }

  Future<void> _onLoadAnnouncements(
      LoadAnnouncements event,
      Emitter<AnnouncementState> emit,
      ) async {
    emit(AnnouncementLoading());

    try {
      await emit.forEach(
        _repository.getAnnouncementsStream(event.batchId),
        onData: (announcements) => AnnouncementsLoaded(announcements),
      );
    } catch (e) {
      emit(AnnouncementError(e.toString()));
    }
  }


  Future<void> _onCreateAnnouncement(
      CreateAnnouncement event,
      Emitter<AnnouncementState> emit,
      ) async {
    emit(AnnouncementCreating());
    try {
      await _repository.createAnnouncement(
        batchId: event.batchId,
        title: event.title,
        message: event.message,
        priority: event.priority,
        createdBy: event.createdBy,
        creatorName: event.creatorName,
        pinned: event.pinned,
      );
      emit(AnnouncementCreated());
    } catch (e) {
      emit(AnnouncementCreationError(e.toString()));
    }
  }

  Future<void> _onMarkAsRead(
      MarkAnnouncementAsRead event,
      Emitter<AnnouncementState> emit,
      ) async {
    try {
      await _repository.markAsRead(event.announcementId, event.userId);
      emit(AnnouncementMarkedAsRead());
    } catch (e) {
      emit(AnnouncementError(e.toString()));
    }
  }

  Future<void> _onTogglePin(
      TogglePin event,
      Emitter<AnnouncementState> emit,
      ) async {
    try {
      await _repository.togglePin(event.announcementId, event.pinned);
    } catch (e) {
      emit(AnnouncementError(e.toString()));
    }
  }

  Future<void> _onUpdateAnnouncement(
      UpdateAnnouncement event,
      Emitter<AnnouncementState> emit,
      ) async {
    emit(AnnouncementUpdating());
    try {
      await _repository.updateAnnouncement(
        announcementId: event.announcementId,
        title: event.title,
        message: event.message,
        priority: event.priority,
      );
      emit(AnnouncementUpdated());
    } catch (e) {
      emit(AnnouncementError(e.toString()));
    }
  }

  Future<void> _onDeleteAnnouncement(
      DeleteAnnouncement event,
      Emitter<AnnouncementState> emit,
      ) async {
    emit(AnnouncementDeleting());
    try {
      await _repository.deleteAnnouncement(event.announcementId);
      emit(AnnouncementDeleted());
    } catch (e) {
      emit(AnnouncementError(e.toString()));
    }
  }

  Future<void> _onLoadUnreadCount(
      LoadUnreadCount event,
      Emitter<AnnouncementState> emit,
      ) async {
    try {
      final count = await _repository.getUnreadCount(
        event.batchId,
        event.userId,
      );
      emit(UnreadCountLoaded(count));
    } catch (e) {
      emit(AnnouncementError(e.toString()));
    }
  }

  Future<void> _onRefreshAnnouncements(
      RefreshAnnouncements event,
      Emitter<AnnouncementState> emit,
      ) async {
    // Handled by stream updates
  }

  @override
  Future<void> close() {
    _announcementsSubscription?.cancel();
    return super.close();
  }
}