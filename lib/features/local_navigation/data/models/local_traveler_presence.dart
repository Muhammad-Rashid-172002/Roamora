import 'package:cloud_firestore/cloud_firestore.dart';

class LocalTravelerPresence {
  const LocalTravelerPresence({
    required this.id,
    required this.userId,
    required this.name,
    required this.country,
    required this.photoUrl,
    required this.arrivalDate,
    required this.departureDate,
    required this.interests,
    required this.languages,
  });

  final String id;
  final String userId;
  final String name;
  final String country;
  final String? photoUrl;
  final DateTime? arrivalDate;
  final DateTime? departureDate;
  final List<String> interests;
  final List<String> languages;

  factory LocalTravelerPresence.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};

    return LocalTravelerPresence(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      name: data['displayName'] as String? ?? 'Traveler',
      country: data['country'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      arrivalDate: (data['arrivalDate'] as Timestamp?)?.toDate(),
      departureDate: (data['departureDate'] as Timestamp?)?.toDate(),
      interests: List<String>.from(data['interests'] as List? ?? const []),
      languages: List<String>.from(data['languages'] as List? ?? const []),
    );
  }
}
