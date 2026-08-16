import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import 'models/trip_item.dart';

class TripsRepository {
  TripsRepository({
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

  Stream<List<TripItem>> watchTrips() {
    return _firestore
        .collection(FirestorePaths.trips)
        .where('userId', isEqualTo: _uid)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(TripItem.fromDoc).toList(),
        );
  }

  Stream<TripItem?> watchTrip(String tripId) {
    return _firestore
        .collection(FirestorePaths.trips)
        .doc(tripId)
        .snapshots()
        .map((doc) => doc.exists ? TripItem.fromDoc(doc) : null);
  }

  Future<String> createTrip({
    required String destination,
    required String country,
    required DateTime startDate,
    required DateTime endDate,
    num? budget,
    String currency = 'USD',
  }) async {
    final ref = _firestore.collection(FirestorePaths.trips).doc();

    await ref.set({
      'userId': _uid,
      'destination': destination.trim(),
      'country': country.trim(),
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': 'upcoming',
      'aiItineraryReady': false,
      'budget': budget,
      'currency': currency,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return ref.id;
  }
}
