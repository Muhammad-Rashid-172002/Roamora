import 'package:cloud_firestore/cloud_firestore.dart';

class HomeTrip {
  const HomeTrip({
    required this.id,
    required this.destination,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.aiItineraryReady,
  });

  final String id;
  final String destination;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final bool aiItineraryReady;

  factory HomeTrip.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};

    return HomeTrip(
      id: document.id,
      destination: (data['destination'] as String?) ?? 'Upcoming trip',
      country: (data['country'] as String?) ?? '',
      startDate:
          (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      aiItineraryReady: data['aiItineraryReady'] as bool? ?? false,
    );
  }
}
