import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/local_repository.dart';
import '../../data/models/local_traveler_presence.dart';
import '../widgets/local_cards.dart';

class LocalDiscoverScreen extends StatelessWidget {
  LocalDiscoverScreen({
    super.key,
    required this.onTravelerTap,
  });

  final ValueChanged<String> onTravelerTap;
  final LocalRepository _repository = LocalRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _repository.watchLocalProfile(),
        builder: (context, profileSnapshot) {
          final profile = profileSnapshot.data ?? const <String, dynamic>{};
          final city = profile['city'] as String? ?? 'Your city';
          final cityKey = _repository.cityKeyFromProfile(profile);

          return SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Discover',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Travelers currently discovering $city.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          children: [
                            SizedBox(width: 16),
                            Icon(
                              Icons.search_rounded,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Search travelers',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<LocalTravelerPresence>>(
                    stream: _repository.watchTravelersInCity(cityKey),
                    builder: (context, snapshot) {
                      final travelers =
                          snapshot.data ?? const <LocalTravelerPresence>[];

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (travelers.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text(
                              'No visible travelers in this city right now.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 190,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: travelers.length,
                        itemBuilder: (context, index) {
                          final traveler = travelers[index];
                          return LocalTravelerCard(
                            traveler: traveler,
                            onTap: () => onTravelerTap(traveler.userId),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
