import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/models/trip_item.dart';
import '../data/trips_repository.dart';

class TripDetailsScreen extends StatelessWidget {
  TripDetailsScreen({
    super.key,
    required this.tripId,
  });

  final String tripId;
  final TripsRepository _repository = TripsRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(),
      body: StreamBuilder<TripItem?>(
        stream: _repository.watchTrip(tripId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final trip = snapshot.data;
          if (trip == null) {
            return const Center(child: Text('Trip not found.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                [trip.destination, if (trip.country.isNotEmpty) trip.country]
                    .join(', '),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_date(trip.startDate)} – ${_date(trip.endDate)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              _TripBlock(
                icon: Icons.auto_awesome_rounded,
                title: 'AI itinerary',
                value:
                    trip.aiItineraryReady ? 'Ready to explore' : 'Not generated yet',
              ),
              _TripBlock(
                icon: Icons.payments_outlined,
                title: 'Trip budget',
                value: trip.budget == null
                    ? 'Not set'
                    : '${trip.currency} ${trip.budget}',
              ),
              _TripBlock(
                icon: Icons.verified_outlined,
                title: 'Status',
                value: trip.status,
              ),
            ],
          );
        },
      ),
    );
  }

  static String _date(DateTime value) =>
      '${value.day}/${value.month}/${value.year}';
}

class _TripBlock extends StatelessWidget {
  const _TripBlock({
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 13),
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
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
