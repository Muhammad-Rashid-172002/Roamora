import 'package:cloud_firestore/cloud_firestore.dart';

class LocalHelpRequest {
  const LocalHelpRequest({
    required this.id,
    required this.travelerId,
    required this.travelerName,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    required this.interestedLocalIds,
  });

  final String id;
  final String travelerId;
  final String travelerName;
  final String title;
  final String description;
  final String category;
  final DateTime? createdAt;
  final List<String> interestedLocalIds;

  factory LocalHelpRequest.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};

    return LocalHelpRequest(
      id: doc.id,
      travelerId: data['travelerId'] as String? ?? '',
      travelerName: data['travelerName'] as String? ?? 'Traveler',
      title: data['title'] as String? ?? 'Local request',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'Local help',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      interestedLocalIds:
          List<String>.from(data['interestedLocalIds'] as List? ?? const []),
    );
  }
}
