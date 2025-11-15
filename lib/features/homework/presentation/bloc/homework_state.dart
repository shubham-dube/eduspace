part of 'homework_bloc.dart';

abstract class HomeworkState {}

// Initial state
class HomeworkInitial extends HomeworkState {}

// Loading states
class HomeworkLoading extends HomeworkState {}
class HomeworkDetailsLoading extends HomeworkState {}
class AllSubmissionsLoading extends HomeworkState {}
class HomeworkCreating extends HomeworkState {}
class HomeworkSubmitting extends HomeworkState {}
class SubmissionUpdating extends HomeworkState {}
class HomeworkDeleting extends HomeworkState {}

// Loaded states
class HomeworkLoaded extends HomeworkState {
  final List<HomeworkModel> homework;
  HomeworkLoaded(this.homework);
}

class HomeworkDetailsLoaded extends HomeworkState {
  final HomeworkModel homework;
  final HomeworkSubmission? userSubmission;
  final List<HomeworkSubmission> allSubmissions;

  HomeworkDetailsLoaded({
    required this.homework,
    this.userSubmission,
    this.allSubmissions = const [],
  });
}

class SubmissionLoaded extends HomeworkState {
  final HomeworkSubmission? submission;
  SubmissionLoaded(this.submission);
}

class AllSubmissionsLoaded extends HomeworkState {
  final List<HomeworkSubmission> submissions;
  AllSubmissionsLoaded(this.submissions);
}

// Success states
class HomeworkCreated extends HomeworkState {}
class HomeworkSubmitted extends HomeworkState {}
class SubmissionUpdated extends HomeworkState {}
class HomeworkDeleted extends HomeworkState {}

// Error state
class HomeworkError extends HomeworkState {
  final String message;
  HomeworkError(this.message);
}

class HomeworkSubmitError extends HomeworkState {
  final String message;
  HomeworkSubmitError(this.message);
}

class HomeworkCreationError extends HomeworkState {
  final String message;
  HomeworkCreationError(this.message);
}

class SubmissionsLoadError extends HomeworkState {
  final String message;
  SubmissionsLoadError(this.message);
}

class HomeworkDetailsLoadError extends HomeworkState {
  final String message;
  HomeworkDetailsLoadError(this.message);
}

class AllSubmissionLoadError extends HomeworkState {
  final String message;
  AllSubmissionLoadError(this.message);
}