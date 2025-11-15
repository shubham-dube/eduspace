import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/domain/models/app_user.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _usersCollection = 'users';

  // Get user profile
  Future<AppUser?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection(_usersCollection).doc(uid).get();

      if (!doc.exists) return null;
      return AppUser.fromJson(doc.data()!);
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Update profile name
  Future<void> updateName(String uid, String name) async {
    try {
      await _firestore.collection(_usersCollection).doc(uid).update({
        'name': name,
      });
    } catch (e) {
      throw Exception('Failed to update name: $e');
    }
  }

  // Update roles
  Future<void> updateRoles(String uid, List<String> roles) async {
    try {
      if (roles.isEmpty) {
        throw Exception('User must have at least one role');
      }

      await _firestore.collection(_usersCollection).doc(uid).update({
        'roles': roles,
      });
    } catch (e) {
      throw Exception('Failed to update roles: $e');
    }
  }

  // Stream user profile
  Stream<AppUser?> streamUserProfile(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      return AppUser.fromJson(snapshot.data()!);
    });
  }

  // Delete account (optional - requires additional security)
  Future<void> deleteAccount(String uid) async {
    try {
      // Delete user document
      await _firestore.collection(_usersCollection).doc(uid).delete();

      // Note: Firebase Auth user deletion should be done separately
      // This only deletes Firestore data
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }
}