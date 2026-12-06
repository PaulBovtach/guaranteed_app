import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Profile document `users/{uid}` (parent of the `purchases` subcollection).
abstract interface class UserRepository {
  Future<void> saveProfile(AppUser user);
  Future<void> updatePhotoUrl(String uid, String photoUrl);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  /// Creates or merges the profile; called after every sign-in.
  @override
  Future<void> saveProfile(AppUser user) => _doc(user.id).set({
    'name': user.name,
    'email': user.email,
    'photoUrl': user.photoURL,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  @override
  Future<void> updatePhotoUrl(String uid, String photoUrl) => _doc(uid).set({
    'photoUrl': photoUrl,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}
