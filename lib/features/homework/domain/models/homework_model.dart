import 'package:cloud_firestore/cloud_firestore.dart';

class HomeworkModel {
  final String homeworkId;
  final String batchId;
  final String title;
  final String description;
  final DateTime dueDate;
  final String? fileUrl;
  final String? fileName;
  final String createdBy;
  final String creatorName;
  final DateTime createdAt;

  HomeworkModel({
    required this.homeworkId,
    required this.batchId,
    required this.title,
    required this.description,
    required this.dueDate,
    this.fileUrl,
    this.fileName,
    required this.createdBy,
    required this.creatorName,
    required this.createdAt,
  });

  // Convert from Firestore document
  factory HomeworkModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HomeworkModel(
      homeworkId: doc.id,
      batchId: data['batchId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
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
      'description': description,
      'dueDate': Timestamp.fromDate(dueDate),
      'fileUrl': fileUrl,
      'fileName': fileName,
      'createdBy': createdBy,
      'creatorName': creatorName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Check if homework is overdue
  bool get isOverdue => DateTime.now().isAfter(dueDate);

  // Get days remaining
  int get daysRemaining {
    final now = DateTime.now();
    if (isOverdue) return 0;
    return dueDate.difference(now).inDays;
  }

  // Check if due today
  bool get isDueToday {
    final now = DateTime.now();
    return dueDate.year == now.year &&
        dueDate.month == now.month &&
        dueDate.day == now.day;
  }
}

class HomeworkSubmission {
  final String submissionId;
  final String homeworkId;
  final String studentId;
  final String studentName;
  final String fileUrl;
  final String fileName;
  final DateTime submittedAt;
  final String? feedback;
  final int? score;

  HomeworkSubmission({
    required this.submissionId,
    required this.homeworkId,
    required this.studentId,
    required this.studentName,
    required this.fileUrl,
    required this.fileName,
    required this.submittedAt,
    this.feedback,
    this.score,
  });

  // Convert from Firestore document
  factory HomeworkSubmission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HomeworkSubmission(
      submissionId: doc.id,
      homeworkId: data['homeworkId'] ?? '',
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      fileName: data['fileName'] ?? '',
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      feedback: data['feedback'],
      score: data['score'],
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'homeworkId': homeworkId,
      'studentId': studentId,
      'studentName': studentName,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'feedback': feedback,
      'score': score,
    };
  }

  // Copy with method for updates
  HomeworkSubmission copyWith({
    String? feedback,
    int? score,
  }) {
    return HomeworkSubmission(
      submissionId: submissionId,
      homeworkId: homeworkId,
      studentId: studentId,
      studentName: studentName,
      fileUrl: fileUrl,
      fileName: fileName,
      submittedAt: submittedAt,
      feedback: feedback ?? this.feedback,
      score: score ?? this.score,
    );
  }
}