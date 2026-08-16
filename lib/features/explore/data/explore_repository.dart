import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../home/data/models/home_experience.dart';
import 'models/explore_person.dart';

class ExploreRepository {
  ExploreRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get _uid => _auth.currentUser?.uid;

  Stream<List<HomeExperience>> watchExperiences() {
    return _firestore
        .collection(FirestorePaths.experiences)
        .where('isPublished', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(40)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(HomeExperience.fromDocument).toList(),
        );
  }

  Stream<List<ExplorePerson>> watchPeople(String role) {
    return _firestore
        .collection(FirestorePaths.users)
        .where('role', isEqualTo: role)
        .where('verificationStatus', isEqualTo: 'approved')
        .limit(40)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .where((doc) => doc.id != _uid)
              .map(ExplorePerson.fromDoc)
              .toList(),
        );
  }
}
