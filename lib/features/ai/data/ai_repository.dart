import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';

class AiRepository {
  AiRepository({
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

  Stream<QuerySnapshot<Map<String, dynamic>>> watchRecentRequests() {
    return _firestore
        .collection(FirestorePaths.aiPlanRequests)
        .where('userId', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots();
  }

  Future<void> requestPlan(String prompt) async {
    final value = prompt.trim();
    if (value.length < 10) {
      throw ArgumentError('Tell Roamora a little more about your trip.');
    }

    await _firestore.collection(FirestorePaths.aiPlanRequests).add({
      'userId': _uid,
      'prompt': value,
      'status': 'pending',
      'result': null,
      'error': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
