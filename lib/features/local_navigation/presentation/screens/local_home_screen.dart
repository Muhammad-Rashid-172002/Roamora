import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/local_repository.dart';
import '../../data/models/local_help_request.dart';
import '../../data/models/local_traveler_presence.dart';
import '../widgets/local_cards.dart';

class LocalHomeScreen extends StatelessWidget {
  LocalHomeScreen({
    super.key,
    required this.onTravelerTap,
    required this.onViewAllTravelers,
    required this.onViewAllRequests,
  });

  final ValueChanged<String> onTravelerTap;
  final VoidCallback onViewAllTravelers;
  final VoidCallback onViewAllRequests;

  final LocalRepository _repository = LocalRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _repository.watchLocalProfile(),
        builder: (context, profileSnapshot) {
          final profile = profileSnapshot.data ?? const <String, dynamic>{};
          final city = profile['city'] as String? ?? 'your city';
          final name =
              (profile['displayName'] as String? ?? 'Local').split(' ').first;
          final cityKey = _repository.cityKeyFromProfile(profile);

          return SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, $name',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'What’s happening in $city?',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 26,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.softOrange,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.location_city_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                _ModeBanner(city: city),
                const SizedBox(height: 28),
                _SectionHeader(
                  title: 'Travelers visiting $city',
                  action: 'See all',
                  onTap: onViewAllTravelers,
                ),
                const SizedBox(height: 10),
                _TravelersRow(
                  repository: _repository,
                  cityKey: cityKey,
                  onTravelerTap: onTravelerTap,
                ),
                const SizedBox(height: 28),
                _SectionHeader(
                  title: 'Local requests',
                  action: 'View all',
                  onTap: onViewAllRequests,
                ),
                const SizedBox(height: 10),
                _RequestsPreview(
                  repository: _repository,
                  cityKey: cityKey,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ModeBanner extends StatelessWidget {
  const _ModeBanner({required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.softOrange,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.favorite_outline_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Help travelers experience $city through real local knowledge.',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _TravelersRow extends StatelessWidget {
  const _TravelersRow({
    required this.repository,
    required this.cityKey,
    required this.onTravelerTap,
  });

  final LocalRepository repository;
  final String cityKey;
  final ValueChanged<String> onTravelerTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<LocalTravelerPresence>>(
      stream: repository.watchTravelersInCity(cityKey),
      builder: (context, snapshot) {
        final travelers = snapshot.data ?? const <LocalTravelerPresence>[];

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 170,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (travelers.isEmpty) {
          return const _EmptyCard(
            icon: Icons.flight_land_rounded,
            text: 'No visible travelers are arriving right now.',
          );
        }

        return SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: travelers.take(8).length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final traveler = travelers[index];
              return LocalTravelerCard(
                traveler: traveler,
                onTap: () => onTravelerTap(traveler.userId),
              );
            },
          ),
        );
      },
    );
  }
}

class _RequestsPreview extends StatelessWidget {
  const _RequestsPreview({
    required this.repository,
    required this.cityKey,
  });

  final LocalRepository repository;
  final String cityKey;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<LocalHelpRequest>>(
      stream: repository.watchOpenRequests(cityKey),
      builder: (context, snapshot) {
        final requests = snapshot.data ?? const <LocalHelpRequest>[];

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (requests.isEmpty) {
          return const _EmptyCard(
            icon: Icons.forum_outlined,
            text: 'No open traveler requests in your city yet.',
          );
        }

        return Column(
          children: requests.take(2).map((request) {
            return LocalRequestCard(
              request: request,
              interested:
                  request.interestedLocalIds.contains(repository.uid),
              onInterested: () => repository.markInterested(request.id),
            );
          }).toList(),
        );
      },
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
