part of 'homework_bloc.dart';

abstract class HomeworkState {}

// Initial state
class HomeworkInitial extends HomeworkState {}

// Loading states
class HomeworkLoading extends HomeworkState {}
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