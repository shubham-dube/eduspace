part of 'test_bloc.dart';

abstract class TestEvent {}

// Load tests for a batch
class LoadTests extends TestEvent {
  final String batchId;
  LoadTests(this.batchId);
}

// Load test details
class LoadTestDetails extends TestEvent {
  final String testId;
  LoadTestDetails(this.testId);
}

// Create test
class CreateTest extends TestEvent {
  final String batchId;
  final String title;
  final String type;
  final String description;
  final DateTime scheduledDate;
  final int totalMarks;
  final int duration;
  final String createdBy;
  final String creatorName;
  final PlatformFile? questionPaper;

  CreateTest({
    required this.batchId,
    required this.title,
    required this.type,
    required this.description,
    required this.scheduledDate,
    required this.totalMarks,
    required this.duration,
    required this.createdBy,
    required this.creatorName,
    this.questionPaper,
  });
}

// Submit test
class SubmitTest extends TestEvent {
  final String testId;
  final String studentId;
  final String studentName;
  final PlatformFile file;

  SubmitTest({
    required this.testId,
    required this.studentId,
    required this.studentName,
    required this.file,
  });
}

// Load submission
class LoadSubmission extends TestEvent {
  final String testId;
  final String studentId;

  LoadSubmission({
    required this.testId,
    required this.studentId,
  });
}

// Load all submissions
class LoadAllSubmissions extends TestEvent {
  final String testId;
  LoadAllSubmissions(this.testId);
}

// Update submission (score/feedback/grade)
class UpdateSubmission extends TestEvent {
  final String testId;
  final String studentId;
  final int? score;
  final String? feedback;
  final String? grade;

  UpdateSubmission({
    required this.testId,
    required this.studentId,
    this.score,
    this.feedback,
    this.grade,
  });
}

// Delete test
class DeleteTest extends TestEvent {
  final String testId;
  DeleteTest(this.testId);
}

// Load test statistics
class LoadTestStatistics extends TestEvent {
  final String testId;
  LoadTestStatistics(this.testId);
}

// Refresh tests
class RefreshTests extends TestEvent {}