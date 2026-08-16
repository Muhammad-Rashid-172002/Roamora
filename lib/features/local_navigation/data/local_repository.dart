import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/local_conversation.dart';
import 'models/local_help_request.dart';
import 'models/local_traveler_presence.dart';

class LocalRepository {
  LocalRepository({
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

  Stream<Map<String, dynamic>> watchLocalProfile() {
    return _firestore.collection('users').doc(uid).snapshots().map(
          (doc) => doc.data() ?? const <String, dynamic>{},
        );
  }

  Stream<List<LocalTravelerPresence>> watchTravelersInCity(String cityKey) {
    if (cityKey.isEmpty) {
      return Stream.value(const <LocalTravelerPresence>[]);
    }

    return _firestore
        .collection('travelerPresence')
        .where('cityKey', isEqualTo: cityKey)
        .where('isVisible', isEqualTo: true)
        .limit(30)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(LocalTravelerPresence.fromDoc)
              .where((traveler) => traveler.userId != uid)
              .toList(growable: false),
        );
  }

  Stream<List<LocalHelpRequest>> watchOpenRequests(String cityKey) {
    if (cityKey.isEmpty) {
      return Stream.value(const <LocalHelpRequest>[]);
    }

    return _firestore
        .collection('localHelpRequests')
        .where('cityKey', isEqualTo: cityKey)
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(LocalHelpRequest.fromDoc).toList(growable: false),
        );
  }

  Future<void> markInterested(String requestId) async {
    await _firestore.collection('localHelpRequests').doc(requestId).update({
      'interestedLocalIds': FieldValue.arrayUnion([uid]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<LocalConversation>> watchConversations() {
    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: uid)
        .orderBy('updatedAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LocalConversation.fromDoc(doc, uid))
              .toList(growable: false),
        );
  }

  String cityKeyFromProfile(Map<String, dynamic> profile) {
    final city = (profile['city'] as String? ?? '').trim().toLowerCase();
    final country = (profile['country'] as String? ?? '').trim().toLowerCase();
    if (city.isEmpty) return '';
    return '$city|$country';
  }
}
