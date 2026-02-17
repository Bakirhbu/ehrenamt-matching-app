import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreServices {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------- USERS ----------------
  Future<void> createUserDoc({
    required String uid,
    required String email,
    required String role, // "volunteer" | "organization"
  }) async {
    await _db.collection('users').doc(uid).set({
      "email": email,
      "role": role,
      "skills": <String>[],
      "interests": <String>[],
      "location": "",
      "availability": "",
      "lastSeenMatchAt": FieldValue.serverTimestamp(),
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> getUserDoc(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamUserDoc(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<void> updateVolunteerProfile({
    required String uid,
    required List<String> skills,
    required List<String> interests,
    required String location,
    required String availability,
  }) async {
    await _db.collection('users').doc(uid).update({
      "skills": skills,
      "interests": interests,
      "location": location,
      "availability": availability,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLastSeenMatchAt(String uid) async {
    await _db.collection('users').doc(uid).update({
      "lastSeenMatchAt": FieldValue.serverTimestamp(),
    });
  }

  // ---------------- PROJECTS ----------------
  Stream<QuerySnapshot<Map<String, dynamic>>> streamProjects() {
    return _db.collection('projects').orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> addProject(Map<String, String> project) async {
    await _db.collection('projects').add({
      ...project,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}
