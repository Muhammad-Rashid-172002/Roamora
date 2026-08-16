import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';

class ProfileRepository {
  ProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get uid {
    final value = _auth.currentUser?.uid;
    if (value == null) throw StateError('No authenticated user.');
    return value;
  }

  Stream<Map<String, dynamic>> watchProfile() {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.data() ?? const <String, dynamic>{});
  }

  Future<void> updateProfile({
    String? displayName,
    String? city,
    String? country,
    List<String>? languages,
    List<String>? interests,
  }) async {
    final values = <String, dynamic>{
      if (displayName != null) 'displayName': displayName.trim(),
      if (city != null) 'city': city.trim(),
      if (country != null) 'country': country.trim(),
      if (languages != null) 'languages': languages,
      if (interests != null) 'interests': interests,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .set(values, SetOptions(merge: true));

    if (displayName != null) {
      await _auth.currentUser?.updateDisplayName(displayName.trim());
    }
  }

  Future<void> signOut() => _auth.signOut();
}
