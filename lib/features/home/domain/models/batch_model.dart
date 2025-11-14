import 'package:cloud_firestore/cloud_firestore.dart';

class Batch {
  final String batchId;
  final String name;
  final String code;
  final String createdBy;
  final List<String> teachers;
  final List<String> students;
  final DateTime createdAt;

  Batch({
    required this.batchId,
    required this.name,
    required this.code,
    required this.createdBy,
    required this.teachers,
    required this.students,
    required this.createdAt,
  });

  // Get total student count
  int get studentCount => students.length;

  // Check if user is teacher
  bool isTeacher(String uid) => teachers.contains(uid);

  // Check if user is student
  bool isStudent(String uid) => students.contains(uid);

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'name': name,
      'code': code,
      'createdBy': createdBy,
      'teachers': teachers,
      'students': students,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // From JSON
  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      batchId: json['batchId'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      createdBy: json['createdBy'] as String,
      teachers: List<String>.from(json['teachers'] as List),
      students: List<String>.from(json['students'] as List),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  // Copy with
  Batch copyWith({
    String? batchId,
    String? name,
    String? code,
    String? createdBy,
    List<String>? teachers,
    List<String>? students,
    DateTime? createdAt,
  }) {
    return Batch(
      batchId: batchId ?? this.batchId,
      name: name ?? this.name,
      code: code ?? this.code,
      createdBy: createdBy ?? this.createdBy,
      teachers: teachers ?? this.teachers,
      students: students ?? this.students,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}