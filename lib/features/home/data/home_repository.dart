import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/home_experience.dart';
import 'models/home_trip.dart';
import 'models/home_user.dart';

class HomeRepository {
  HomeRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No authenticated user found.');
    }
    return uid;
  }

  Stream<HomeUser> watchCurrentUser() {
    return _firestore.collection('users').doc(_uid).snapshots().map(
          HomeUser.fromDocument,
        );
  }

  Stream<HomeTrip?> watchUpcomingTrip() {
    final now = Timestamp.fromDate(DateTime.now());

    return _firestore
        .collection('trips')
        .where('userId', isEqualTo: _uid)
        .where('endDate', isGreaterThanOrEqualTo: now)
        .orderBy('endDate')
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return HomeTrip.fromDocument(snapshot.docs.first);
    });
  }

  Stream<List<HomeExperience>> watchRecommendedExperiences() {
    return _firestore
        .collection('experiences')
        .where('isPublished', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(HomeExperience.fromDocument)
              .toList(growable: false),
        );
  }

  Stream<int> watchUnreadNotificationsCount() {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: _uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
