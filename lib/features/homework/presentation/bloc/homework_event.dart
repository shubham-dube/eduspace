part of 'homework_bloc.dart';

abstract class HomeworkEvent {}

// Load homework for a batch
class LoadHomework extends HomeworkEvent {
  final String batchId;
  LoadHomework(this.batchId);
}

// Load homework details
class LoadHomeworkDetails extends HomeworkEvent {
  final String homeworkId;
  LoadHomeworkDetails(this.homeworkId);
}

// Create homework
class CreateHomework extends HomeworkEvent {
  final String batchId;
  final String title;
  final String description;
  final DateTime dueDate;
  final String createdBy;
  final String creatorName;
  final PlatformFile? attachmentFile;

  CreateHomework({
    required this.batchId,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.createdBy,
    required this.creatorName,
    this.attachmentFile,
  });
}

// Submit homework
class SubmitHomework extends HomeworkEvent {
  final String homeworkId;
  final String studentId;
  final String studentName;
  final PlatformFile file;

  SubmitHomework({
    required this.homeworkId,
    required this.studentId,
    required this.studentName,
    required this.file,
  });
}

// Load submission
class LoadSubmission extends HomeworkEvent {
  final String homeworkId;
  final String studentId;

  LoadSubmission({
    required this.homeworkId,
    required this.studentId,
  });
}

// Load all submissions
class LoadAllSubmissions extends HomeworkEvent {
  final String homeworkId;
  LoadAllSubmissions(this.homeworkId);
}

// Update submission (feedback/score)
class UpdateSubmission extends HomeworkEvent {
  final String homeworkId;
  final String studentId;
  final String? feedback;
  final int? score;

  UpdateSubmission({
    required this.homeworkId,
    required this.studentId,
    this.feedback,
    this.score,
  });
}

// Delete homework
class DeleteHomework extends HomeworkEvent {
  final String homeworkId;
  DeleteHomework(this.homeworkId);
}

// Refresh homework
class RefreshHomework extends HomeworkEvent {}