import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final List<String> roles; // ["teacher", "student"]
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.roles,
    required this.createdAt,
  });

  // Check user role
  bool get isTeacher => roles.contains('teacher');
  bool get isStudent => roles.contains('student');
  bool get isBoth => isTeacher && isStudent;

  // Convert to Firestore document
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'roles': roles,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore document
  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      photoUrl: json['photoUrl'] as String?,
      roles: List<String>.from(json['roles'] as List),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  // Create from Firebase User (initial creation)
  factory AppUser.fromFirebaseUser({
    required String uid,
    required String name,
    required String email,
    String? photoUrl,
    List<String> roles = const [],
  }) {
    return AppUser(
      uid: uid,
      name: name,
      email: email,
      photoUrl: photoUrl,
      roles: roles,
      createdAt: DateTime.now(),
    );
  }

  // Copy with method for updating roles
  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    List<String>? roles,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      roles: roles ?? this.roles,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}