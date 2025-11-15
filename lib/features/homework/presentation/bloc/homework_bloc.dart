import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models/homework_model.dart';
import '../../domain/repositories/homework_repository.dart';
part 'homework_event.dart';
part 'homework_state.dart';

class HomeworkBloc extends Bloc<HomeworkEvent, HomeworkState> {
  final HomeworkRepository _repository;
  StreamSubscription? _homeworkSubscription;
  StreamSubscription? _submissionsSubscription;

  HomeworkBloc(this._repository) : super(HomeworkInitial()) {
    on<LoadHomework>(_onLoadHomework);
    on<LoadHomeworkDetails>(_onLoadHomeworkDetails);
    on<CreateHomework>(_onCreateHomework);
    on<SubmitHomework>(_onSubmitHomework);
    on<LoadSubmission>(_onLoadSubmission);
    on<LoadAllSubmissions>(_onLoadAllSubmissions);
    on<UpdateSubmission>(_onUpdateSubmission);
    on<DeleteHomework>(_onDeleteHomework);
    on<RefreshHomework>(_onRefreshHomework);
  }

  // Load homework for a batch
  Future<void> _onLoadHomework(
      LoadHomework event,
      Emitter<HomeworkState> emit,
      ) async {
    emit(HomeworkLoading());

    try {
      await emit.forEach(
        _repository.getHomeworkStream(event.batchId),
        onData: (homework) => HomeworkLoaded(homework),
      );
    } catch (e) {
      emit(HomeworkError(e.toString()));
    }
  }


  // Load homework details
  Future<void> _onLoadHomeworkDetails(
      LoadHomeworkDetails event,
      Emitter<HomeworkState> emit,
      ) async {
    emit(HomeworkDetailsLoading());
    try {
      final homework = await _repository.getHomework(event.homeworkId);
      emit(HomeworkDetailsLoaded(homework: homework));
    } catch (e) {
      emit(HomeworkDetailsLoadError(e.toString()));
    }
  }

  // Create homework
  Future<void> _onCreateHomework(
      CreateHomework event,
      Emitter<HomeworkState> emit,
      ) async {
    emit(HomeworkCreating());
    try {
      await _repository.createHomework(
        batchId: event.batchId,
        title: event.title,
        description: event.description,
        dueDate: event.dueDate,
        createdBy: event.createdBy,
        creatorName: event.creatorName,
        attachmentFile: event.attachmentFile,
      );
      emit(HomeworkCreated());
    } catch (e) {
      emit(HomeworkCreationError(e.toString()));
    }
  }

  // Submit homework
  Future<void> _onSubmitHomework(
      SubmitHomework event,
      Emitter<HomeworkState> emit,
      ) async {
    emit(HomeworkSubmitting());
    try {
      await _repository.submitHomework(
        homeworkId: event.homeworkId,
        studentId: event.studentId,
        studentName: event.studentName,
        file: event.file,
      );
      emit(HomeworkSubmitted());
    } catch (e) {
      emit(HomeworkSubmitError(e.toString()));
    }
  }

  // Load submission
  Future<void> _onLoadSubmission(
      LoadSubmission event,
      Emitter<HomeworkState> emit,
      ) async {
    try {
      final submission = await _repository.getSubmission(
        event.homeworkId,
        event.studentId,
      );
      emit(SubmissionLoaded(submission));
    } catch (e) {
      emit(SubmissionsLoadError(e.toString()));
    }
  }

  // Load all submissions
  Future<void> _onLoadAllSubmissions(
      LoadAllSubmissions event,
      Emitter<HomeworkState> emit,
      ) async {
    try {
      await emit.forEach(
        _repository.getSubmissionsStream(event.homeworkId),
        onData: (submissions) => AllSubmissionsLoaded(submissions),
      );
    } catch (e) {
      emit(AllSubmissionLoadError(e.toString()));
    }
  }


  // Update submission
  Future<void> _onUpdateSubmission(
      UpdateSubmission event,
      Emitter<HomeworkState> emit,
      ) async {
    emit(SubmissionUpdating());
    try {
      await _repository.updateSubmission(
        homeworkId: event.homeworkId,
        studentId: event.studentId,
        feedback: event.feedback,
        score: event.score,
      );
      emit(SubmissionUpdated());
    } catch (e) {
      emit(HomeworkSubmitError(e.toString()));
    }
  }

  // Delete homework
  Future<void> _onDeleteHomework(
      DeleteHomework event,
      Emitter<HomeworkState> emit,
      ) async {
    emit(HomeworkDeleting());
    try {
      await _repository.deleteHomework(event.homeworkId);
      emit(HomeworkDeleted());
    } catch (e) {
      emit(HomeworkError(e.toString()));
    }
  }

  // Refresh homework
  Future<void> _onRefreshHomework(
      RefreshHomework event,
      Emitter<HomeworkState> emit,
      ) async {
    // This is handled by stream updates
  }

  @override
  Future<void> close() {
    _homeworkSubscription?.cancel();
    _submissionsSubscription?.cancel();
    return super.close();
  }
}