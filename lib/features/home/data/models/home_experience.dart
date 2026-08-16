import 'package:cloud_firestore/cloud_firestore.dart';

class HomeExperience {
  const HomeExperience({
    required this.id,
    required this.title,
    required this.city,
    required this.currency,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.category,
  });

  final String id;
  final String title;
  final String city;
  final String currency;
  final num price;
  final double rating;
  final int reviewCount;
  final String? imageUrl;
  final String category;

  factory HomeExperience.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};

    return HomeExperience(
      id: document.id,
      title: (data['title'] as String?) ?? 'Local experience',
      city: (data['city'] as String?) ?? '',
      currency: (data['currency'] as String?) ?? 'USD',
      price: data['price'] as num? ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      imageUrl: (data['coverImageUrl'] as String?)?.trim().isNotEmpty == true
          ? (data['coverImageUrl'] as String).trim()
          : null,
      category: (data['category'] as String?) ?? 'Experience',
    );
  }
}
