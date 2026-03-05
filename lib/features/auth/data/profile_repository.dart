import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileRepository {
  ProfileRepository(this._db);
  final FirebaseFirestore _db;

  Future<UserProfile> getProfile(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    if (!snap.exists) {
      throw Exception('No existe users/$uid');
    }
    final data = snap.data()!;
    return UserProfile(
      uid: uid,
      name: (data['name'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      role: (data['role'] ?? '') as String, // admin | worker
      projectId: (data['projectId'] ?? '') as String,
      active: (data['active'] ?? true) as bool,
    );
  }
}

class UserProfile {
  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.projectId,
    required this.active,
  });

  final String uid;
  final String name;
  final String email;
  final String role;
  final String projectId;
  final bool active;
}
