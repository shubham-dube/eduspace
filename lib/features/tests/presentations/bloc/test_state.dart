part of 'test_bloc.dart';

abstract class TestState {}

// Initial state
class TestInitial extends TestState {}

// Loading states
class TestLoading extends TestState {}
class TestSubmissionsLoading extends TestState {}
class TestDetailsLoading extends TestState {}
class TestCreating extends TestState {}
class TestSubmitting extends TestState {}
class SubmissionUpdating extends TestState {}
class TestDeleting extends TestState {}
class StatisticsLoading extends TestState {}

// Loaded states
class TestsLoaded extends TestState {
  final List<TestModel> tests;
  TestsLoaded(this.tests);
}

class TestDetailsLoaded extends TestState {
  final TestModel test;
  final TestSubmission? userSubmission;
  final List<TestSubmission> allSubmissions;

  TestDetailsLoaded({
    required this.test,
    this.userSubmission,
    this.allSubmissions = const [],
  });
}

class SubmissionLoaded extends TestState {
  final TestSubmission? submission;
  SubmissionLoaded(this.submission);
}

class AllSubmissionsLoaded extends TestState {
  final List<TestSubmission> submissions;
  AllSubmissionsLoaded(this.submissions);
}

class StatisticsLoaded extends TestState {
  final Map<String, dynamic> statistics;
  StatisticsLoaded(this.statistics);
}

// Success states
class TestCreated extends TestState {}
class TestSubmitted extends TestState {}
class SubmissionUpdated extends TestState {}
class TestDeleted extends TestState {}

// Error state
class TestError extends TestState {
  final String message;
  TestError(this.message);
}

class TestSubmissionLoadError extends TestState {
  final String message;
  TestSubmissionLoadError(this.message);
}

class TestDetailsLoadError extends TestState {
  final String message;
  TestDetailsLoadError(this.message);
}

class TestCreationError extends TestState {
  final String message;
  TestCreationError(this.message);
}

class TestSubmitError extends TestState {
  final String message;
  TestSubmitError(this.message);
}
