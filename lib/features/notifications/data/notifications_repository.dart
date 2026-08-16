import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';

class NotificationsRepository {
  NotificationsRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final value = _auth.currentUser?.uid;
    if (value == null) throw StateError('No authenticated user.');
    return value;
  }

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> watchItems() {
    return _firestore
        .collection(FirestorePaths.notifications)
        .where('userId', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  Future<void> markRead(String id) async {
    await _firestore
        .collection(FirestorePaths.notifications)
        .doc(id)
        .update({'isRead': true});
  }

  Future<void> markAllRead() async {
    final snapshot = await _firestore
        .collection(FirestorePaths.notifications)
        .where('userId', isEqualTo: _uid)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
