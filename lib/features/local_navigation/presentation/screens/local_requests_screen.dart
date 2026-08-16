import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/local_repository.dart';
import '../../data/models/local_help_request.dart';
import '../widgets/local_cards.dart';

class LocalRequestsScreen extends StatelessWidget {
  LocalRequestsScreen({super.key});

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
          final cityKey = _repository.cityKeyFromProfile(profile);

          return SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Local Requests',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Help travelers get better answers about $city.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<LocalHelpRequest>>(
                    stream: _repository.watchOpenRequests(cityKey),
                    builder: (context, snapshot) {
                      final requests =
                          snapshot.data ?? const <LocalHelpRequest>[];

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (requests.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text(
                              'No open requests right now. New traveler questions will appear here in real time.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                        itemCount: requests.length,
                        itemBuilder: (context, index) {
                          final request = requests[index];

                          return LocalRequestCard(
                            request: request,
                            interested: request.interestedLocalIds
                                .contains(_repository.uid),
                            onInterested: () async {
                              await _repository.markInterested(request.id);
                            },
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
