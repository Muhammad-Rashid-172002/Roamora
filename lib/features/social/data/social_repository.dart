import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';

class SocialRepository {
  SocialRepository({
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

  Stream<Map<String, dynamic>?> watchUser(String userId) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.data());
  }

  Future<void> sendConnectionRequest(String targetUserId) async {
    final ids = [uid, targetUserId]..sort();
    final connectionId = ids.join('_');

    await _firestore
        .collection(FirestorePaths.connections)
        .doc(connectionId)
        .set({
      'participantIds': ids,
      'requestedBy': uid,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
