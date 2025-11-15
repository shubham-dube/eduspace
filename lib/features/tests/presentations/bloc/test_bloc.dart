import 'dart:async';
import 'package:eduspace/features/homework/presentation/bloc/homework_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domains/models/test_model.dart';
import '../../domains/repositories/test_repository.dart';
part 'test_event.dart';
part 'test_state.dart';

class TestBloc extends Bloc<TestEvent, TestState> {
  final TestRepository _repository;
  StreamSubscription? _testsSubscription;
  StreamSubscription? _submissionsSubscription;

  TestBloc(this._repository) : super(TestInitial()) {
    on<LoadTests>(_onLoadTests);
    on<LoadTestDetails>(_onLoadTestDetails);
    on<CreateTest>(_onCreateTest);
    on<SubmitTest>(_onSubmitTest);
    on<LoadSubmission>(_onLoadSubmission);
    on<LoadAllSubmissions>(_onLoadAllSubmissions);
    on<UpdateSubmission>(_onUpdateSubmission);
    on<DeleteTest>(_onDeleteTest);
    on<LoadTestStatistics>(_onLoadTestStatistics);
    on<RefreshTests>(_onRefreshTests);
  }

  // Load tests for a batch
  Future<void> _onLoadTests(
      LoadTests event,
      Emitter<TestState> emit,
      ) async {
    emit(TestLoading());

    try {
      await emit.forEach(
        _repository.getTestsStream(event.batchId),
        onData: (tests) => TestsLoaded(tests),
      );
    } catch (e) {
      emit(TestError(e.toString()));
    }
  }


  // Load test details
  Future<void> _onLoadTestDetails(
      LoadTestDetails event,
      Emitter<TestState> emit,
      ) async {
    emit(TestDetailsLoading());
    try {
      final test = await _repository.getTest(event.testId);
      emit(TestDetailsLoaded(test: test));
    } catch (e) {
      emit(TestDetailsLoadError(e.toString()));
    }
  }

  // Create test
  Future<void> _onCreateTest(
      CreateTest event,
      Emitter<TestState> emit,
      ) async {
    emit(TestCreating());
    try {
      await _repository.createTest(
        batchId: event.batchId,
        title: event.title,
        type: event.type,
        description: event.description,
        scheduledDate: event.scheduledDate,
        totalMarks: event.totalMarks,
        duration: event.duration,
        createdBy: event.createdBy,
        creatorName: event.creatorName,
        questionPaper: event.questionPaper,
      );
      emit(TestCreated());
    } catch (e) {
      emit(TestCreationError(e.toString()));
    }
  }

  // Submit test
  Future<void> _onSubmitTest(
      SubmitTest event,
      Emitter<TestState> emit,
      ) async {
    emit(TestSubmitting());
    try {
      await _repository.submitTest(
        testId: event.testId,
        studentId: event.studentId,
        studentName: event.studentName,
        file: event.file,
      );
      emit(TestSubmitted());
    } catch (e) {
      emit(TestSubmitError(e.toString()));
    }
  }

  // Load submission
  Future<void> _onLoadSubmission(
      LoadSubmission event,
      Emitter<TestState> emit,
      ) async {
    try {
      final submission = await _repository.getSubmission(
        event.testId,
        event.studentId,
      );
      emit(SubmissionLoaded(submission));
    } catch (e) {
      emit(TestSubmissionLoadError(e.toString()));
    }
  }

  // Load all submissions
  Future<void> _onLoadAllSubmissions(
      LoadAllSubmissions event,
      Emitter<TestState> emit,
      ) async {
    try {
      await emit.forEach(
        _repository.getSubmissionsStream(event.testId),
        onData: (submissions) => AllSubmissionsLoaded(submissions),
      );
    } catch (e) {
      emit(TestSubmissionLoadError(e.toString()));
    }
  }

  // Update submission
  Future<void> _onUpdateSubmission(
      UpdateSubmission event,
      Emitter<TestState> emit,
      ) async {
    emit(SubmissionUpdating());
    try {
      await _repository.updateSubmission(
        testId: event.testId,
        studentId: event.studentId,
        score: event.score,
        feedback: event.feedback,
        grade: event.grade,
      );
      emit(SubmissionUpdated());
    } catch (e) {
      emit(TestSubmitError(e.toString()));
    }
  }

  // Delete test
  Future<void> _onDeleteTest(
      DeleteTest event,
      Emitter<TestState> emit,
      ) async {
    emit(TestDeleting());
    try {
      await _repository.deleteTest(event.testId);
      emit(TestDeleted());
    } catch (e) {
      emit(TestError(e.toString()));
    }
  }

  // Load test statistics
  Future<void> _onLoadTestStatistics(
      LoadTestStatistics event,
      Emitter<TestState> emit,
      ) async {
    emit(StatisticsLoading());
    try {
      final statistics = await _repository.getTestStatistics(event.testId);
      emit(StatisticsLoaded(statistics));
    } catch (e) {
      emit(TestError(e.toString()));
    }
  }

  // Refresh tests
  Future<void> _onRefreshTests(
      RefreshTests event,
      Emitter<TestState> emit,
      ) async {
    // This is handled by stream updates
  }

  @override
  Future<void> close() {
    _testsSubscription?.cancel();
    _submissionsSubscription?.cancel();
    return super.close();
  }
}