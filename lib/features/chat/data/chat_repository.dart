import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';

class ChatRepository {
  ChatRepository({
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

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(
    String conversationId,
  ) {
    return _firestore
        .collection(FirestorePaths.conversations)
        .doc(conversationId)
        .collection(FirestorePaths.messages)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots();
  }

  Future<void> sendMessage(
    String conversationId,
    String text,
  ) async {
    final value = text.trim();
    if (value.isEmpty) return;

    final conversationRef = _firestore
        .collection(FirestorePaths.conversations)
        .doc(conversationId);
    final messageRef =
        conversationRef.collection(FirestorePaths.messages).doc();

    final batch = _firestore.batch();

    batch.set(messageRef, {
      'senderId': uid,
      'type': 'text',
      'text': value,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(
      conversationRef,
      {
        'lastMessage': value,
        'lastSenderId': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }
}
