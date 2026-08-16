import 'package:cloud_firestore/cloud_firestore.dart';

class ExplorePerson {
  const ExplorePerson({
    required this.uid,
    required this.name,
    required this.role,
    required this.city,
    required this.country,
    required this.photoUrl,
    required this.interests,
    required this.verified,
  });

  final String uid;
  final String name;
  final String role;
  final String city;
  final String country;
  final String? photoUrl;
  final List<String> interests;
  final bool verified;

  factory ExplorePerson.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ExplorePerson(
      uid: doc.id,
      name: data['displayName'] as String? ?? 'Roamora user',
      role: data['role'] as String? ?? 'traveler',
      city: data['city'] as String? ?? '',
      country: data['country'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      interests: List<String>.from(data['interests'] as List? ?? const []),
      verified: data['verificationStatus'] == 'approved',
    );
  }
}
