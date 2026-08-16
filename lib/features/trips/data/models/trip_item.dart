import 'package:cloud_firestore/cloud_firestore.dart';

class TripItem {
  const TripItem({
    required this.id,
    required this.destination,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.aiItineraryReady,
    required this.budget,
    required this.currency,
  });

  final String id;
  final String destination;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final bool aiItineraryReady;
  final num? budget;
  final String currency;

  factory TripItem.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return TripItem(
      id: doc.id,
      destination: data['destination'] as String? ?? 'Trip',
      country: data['country'] as String? ?? '',
      startDate:
          (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] as String? ?? 'upcoming',
      aiItineraryReady: data['aiItineraryReady'] as bool? ?? false,
      budget: data['budget'] as num?,
      currency: data['currency'] as String? ?? 'USD',
    );
  }
}
