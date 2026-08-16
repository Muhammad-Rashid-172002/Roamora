import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/data/models/home_experience.dart';

class ExperienceDetailsScreen extends StatelessWidget {
  const ExperienceDetailsScreen({
    super.key,
    required this.experienceId,
  });

  final String experienceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(FirestorePaths.experiences)
            .doc(experienceId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final doc = snapshot.data;
          if (doc == null || !doc.exists) {
            return const Center(
              child: Text('This experience is no longer available.'),
            );
          }

          final experience = HomeExperience.fromDocument(doc);
          final data = doc.data() ?? const <String, dynamic>{};
          final description = data['description'] as String? ?? '';
          final hostName = data['hostName'] as String? ?? 'Verified local';
          final duration = data['durationLabel'] as String? ?? '';
          final included =
              List<String>.from(data['included'] as List? ?? const []);
          final notIncluded =
              List<String>.from(data['notIncluded'] as List? ?? const []);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: experience.imageUrl == null
                      ? Container(
                          color: AppColors.softOrange,
                          child: const Icon(
                            Icons.travel_explore_rounded,
                            color: AppColors.primary,
                            size: 48,
                          ),
                        )
                      : Image.network(
                          experience.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.imagePlaceholder,
                            child: const Icon(Icons.image_outlined),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                experience.title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${experience.city} · ${experience.rating.toStringAsFixed(1)} ★ '
                '(${experience.reviewCount})',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 22),
              _InfoCard(
                icon: Icons.person_outline_rounded,
                title: 'Hosted by $hostName',
                value: duration.isEmpty ? 'Local experience' : duration,
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _Heading('About this experience'),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
              if (included.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _Heading('Included'),
                const SizedBox(height: 8),
                ...included.map(
                  (item) => _Bullet(
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    text: item,
                  ),
                ),
              ],
              if (notIncluded.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _Heading('Not included'),
                const SizedBox(height: 8),
                ...notIncluded.map(
                  (item) => _Bullet(
                    icon: Icons.cancel_outlined,
                    color: AppColors.textSecondary,
                    text: item,
                  ),
                ),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Booking checkout will connect to the server-side booking engine.',
                  ),
                ),
              );
            },
            child: const Text('Check availability'),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
