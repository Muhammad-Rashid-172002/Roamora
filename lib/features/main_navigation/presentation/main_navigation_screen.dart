import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../ai/presentation/ai_screen.dart';
import '../../experiences/presentation/experience_details_screen.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../trips/presentation/create_trip_screen.dart';
import '../../trips/presentation/trip_details_screen.dart';
import '../../trips/presentation/trips_screen.dart';
import 'widgets/roamora_bottom_nav.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _setTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        onSearchTap: () => _setTab(1),
        onNotificationsTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NotificationsScreen()),
          );
        },
        onProfileTap: () => _setTab(4),
        onTripTap: (tripId) {
          if (tripId == 'all') {
            _setTab(3);
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TripDetailsScreen(tripId: tripId),
            ),
          );
        },
        onCreateTripTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTripScreen()),
          );
        },
        onExperienceTap: (experienceId) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ExperienceDetailsScreen(experienceId: experienceId),
            ),
          );
        },
        onSeeAllExperiencesTap: () => _setTab(1),
      ),
      const ExploreScreen(),
      const AiScreen(),
      const TripsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: RoamoraBottomNav(
        currentIndex: _currentIndex,
        onTap: _setTab,
      ),
    );
  }
}
