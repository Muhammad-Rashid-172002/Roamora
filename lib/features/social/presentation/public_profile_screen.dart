import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/social_repository.dart';

class PublicProfileScreen extends StatelessWidget {
  PublicProfileScreen({
    super.key,
    required this.userId,
  });

  final String userId;
  final SocialRepository _repository = SocialRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _repository.watchUser(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('Profile unavailable.'));
          }

          final name = data['displayName'] as String? ?? 'Roamora user';
          final role = data['role'] as String? ?? 'traveler';
          final city = data['city'] as String? ?? '';
          final country = data['country'] as String? ?? '';
          final photo = data['photoUrl'] as String?;
          final interests =
              List<String>.from(data['interests'] as List? ?? const []);
          final languages =
              List<String>.from(data['languages'] as List? ?? const []);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: AppColors.softOrange,
                  backgroundImage: photo == null ? null : NetworkImage(photo),
                  child: photo == null
                      ? const Icon(
                          Icons.person_rounded,
                          color: AppColors.primary,
                          size: 48,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${role == 'local' ? 'Local' : 'Traveler'}'
                '${city.isNotEmpty ? ' · $city' : ''}'
                '${country.isNotEmpty ? ', $country' : ''}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 26),
              if (interests.isNotEmpty)
                _ProfileSection(
                  title: 'Interests',
                  items: interests,
                ),
              if (languages.isNotEmpty)
                _ProfileSection(
                  title: 'Languages',
                  items: languages,
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  await _repository.sendConnectionRequest(userId);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Connection request sent.'),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Connect'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: items
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softOrange,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
