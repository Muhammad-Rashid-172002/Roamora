import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/home_repository.dart';
import '../data/models/home_experience.dart';
import '../data/models/home_trip.dart';
import '../data/models/home_user.dart';
import 'widgets/home_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onSearchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onTripTap,
    this.onCreateTripTap,
    this.onExperienceTap,
    this.onSeeAllExperiencesTap,
  });

  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final ValueChanged<String>? onTripTap;
  final VoidCallback? onCreateTripTap;
  final ValueChanged<String>? onExperienceTap;
  final VoidCallback? onSeeAllExperiencesTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeRepository _repository = HomeRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            // Firestore streams update automatically.
            // This small delay gives the user familiar pull-to-refresh feedback.
            await Future<void>.delayed(const Duration(milliseconds: 450));
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              HomeSearchBar(
                onTap: widget.onSearchTap ?? () {},
              ),
              const SizedBox(height: 28),
              HomeSectionHeader(
                title: 'Continue planning',
                actionLabel: 'View trips',
                onAction: widget.onTripTap == null
                    ? () {}
                    : () => widget.onTripTap!('all'),
              ),
              const SizedBox(height: 10),
              _buildUpcomingTrip(),
              const SizedBox(height: 26),
              HomeSectionHeader(
                title: 'Experiences you’ll love',
                actionLabel: 'See all',
                onAction: widget.onSeeAllExperiencesTap ?? () {},
              ),
              const SizedBox(height: 10),
              _buildExperiences(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return StreamBuilder<HomeUser>(
      stream: _repository.watchCurrentUser(),
      builder: (context, userSnapshot) {
        final user = userSnapshot.data;

        return StreamBuilder<int>(
          stream: _repository.watchUnreadNotificationsCount(),
          initialData: 0,
          builder: (context, notificationSnapshot) {
            return HomeHeader(
              name: user?.displayName ?? 'Traveler',
              photoUrl: user?.photoUrl,
              unreadNotifications: notificationSnapshot.data ?? 0,
              onNotificationsTap: widget.onNotificationsTap ?? () {},
              onProfileTap: widget.onProfileTap ?? () {},
            );
          },
        );
      },
    );
  }

  Widget _buildUpcomingTrip() {
    return StreamBuilder<HomeTrip?>(
      stream: _repository.watchUpcomingTrip(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const HomeErrorCard(
            message:
                'We could not load your upcoming trip right now.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const HomeSkeleton();
        }

        final trip = snapshot.data;

        if (trip == null) {
          return NoTripCard(
            onCreateTrip: widget.onCreateTripTap ?? () {},
          );
        }

        return UpcomingTripCard(
          trip: trip,
          onTap: () => widget.onTripTap?.call(trip.id),
        );
      },
    );
  }

  Widget _buildExperiences() {
    return StreamBuilder<List<HomeExperience>>(
      stream: _repository.watchRecommendedExperiences(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const HomeErrorCard(
            message:
                'Experiences are temporarily unavailable. Please try again.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const HomeSkeleton();
        }

        final experiences = snapshot.data ?? const <HomeExperience>[];

        if (experiences.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'New local experiences are coming soon.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          );
        }

        return SizedBox(
          height: 226,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: experiences.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final experience = experiences[index];

              return ExperienceCard(
                experience: experience,
                onTap: () {
                  widget.onExperienceTap?.call(experience.id);
                },
              );
            },
          ),
        );
      },
    );
  }
}
