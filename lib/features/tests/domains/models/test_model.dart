import 'package:cloud_firestore/cloud_firestore.dart';

class TestModel {
  final String testId;
  final String batchId;
  final String title;
  final String type; // 'quiz', 'midterm', 'final', 'practice'
  final String description;
  final DateTime scheduledDate;
  final int totalMarks;
  final int duration; // in minutes
  final String? fileUrl; // Question paper
  final String? fileName;
  final String createdBy;
  final String creatorName;
  final DateTime createdAt;

  TestModel({
    required this.testId,
    required this.batchId,
    required this.title,
    required this.type,
    required this.description,
    required this.scheduledDate,
    required this.totalMarks,
    required this.duration,
    this.fileUrl,
    this.fileName,
    required this.createdBy,
    required this.creatorName,
    required this.createdAt,
  });

  // Convert from Firestore document
  factory TestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TestModel(
      testId: doc.id,
      batchId: data['batchId'] ?? '',
      title: data['title'] ?? '',
      type: data['type'] ?? 'quiz',
      description: data['description'] ?? '',
      scheduledDate: (data['scheduledDate'] as Timestamp).toDate(),
      totalMarks: data['totalMarks'] ?? 100,
      duration: data['duration'] ?? 60,
      fileUrl: data['fileUrl'],
      fileName: data['fileName'],
      createdBy: data['createdBy'] ?? '',
      creatorName: data['creatorName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'batchId': batchId,
      'title': title,
      'type': type,
      'description': description,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'totalMarks': totalMarks,
      'duration': duration,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'createdBy': createdBy,
      'creatorName': creatorName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Check if test is upcoming
  bool get isUpcoming => DateTime.now().isBefore(scheduledDate);

  // Check if test is today
  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.year == now.year &&
        scheduledDate.month == now.month &&
        scheduledDate.day == now.day;
  }

  // Check if test is completed (past)
  bool get isCompleted => DateTime.now().isAfter(scheduledDate);

  // Get days until test
  int get daysUntil {
    if (isCompleted) return 0;
    return scheduledDate.difference(DateTime.now()).inDays;
  }

  // Get test type display name
  String get typeDisplayName {
    switch (type) {
      case 'quiz':
        return 'Quiz';
      case 'midterm':
        return 'Mid-term';
      case 'final':
        return 'Final Exam';
      case 'practice':
        return 'Practice Test';
      default:
        return 'Test';
    }
  }

  // Get test type color
  String get typeColor {
    switch (type) {
      case 'quiz':
        return 'blue';
      case 'midterm':
        return 'purple';
      case 'final':
        return 'red';
      case 'practice':
        return 'green';
      default:
        return 'blue';
    }
  }
}

class TestSubmission {
  final String submissionId;
  final String testId;
  final String studentId;
  final String studentName;
  final String fileUrl;
  final String fileName;
  final DateTime submittedAt;
  final int? score;
  final String? feedback;
  final String? grade; // A+, A, B+, B, C, D, F

  TestSubmission({
    required this.submissionId,
    required this.testId,
    required this.studentId,
    required this.studentName,
    required this.fileUrl,
    required this.fileName,
    required this.submittedAt,
    this.score,
    this.feedback,
    this.grade,
  });

  // Convert from Firestore document
  factory TestSubmission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TestSubmission(
      submissionId: doc.id,
      testId: data['testId'] ?? '',
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      fileName: data['fileName'] ?? '',
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      score: data['score'],
      feedback: data['feedback'],
      grade: data['grade'],
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'testId': testId,
      'studentId': studentId,
      'studentName': studentName,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'score': score,
      'feedback': feedback,
      'grade': grade,
    };
  }

  // Copy with method for updates
  TestSubmission copyWith({
    int? score,
    String? feedback,
    String? grade,
  }) {
    return TestSubmission(
      submissionId: submissionId,
      testId: testId,
      studentId: studentId,
      studentName: studentName,
      fileUrl: fileUrl,
      fileName: fileName,
      submittedAt: submittedAt,
      score: score ?? this.score,
      feedback: feedback ?? this.feedback,
      grade: grade ?? this.grade,
    );
  }

  // Calculate grade from score
  static String calculateGrade(int score, int totalMarks) {
    final percentage = (score / totalMarks) * 100;
    if (percentage >= 90) return 'A+';
    if (percentage >= 85) return 'A';
    if (percentage >= 80) return 'B+';
    if (percentage >= 75) return 'B';
    if (percentage >= 70) return 'C+';
    if (percentage >= 65) return 'C';
    if (percentage >= 60) return 'D';
    return 'F';
  }

  // Get percentage
  double getPercentage(int totalMarks) {
    if (score == null) return 0;
    return (score! / totalMarks) * 100;
  }
}