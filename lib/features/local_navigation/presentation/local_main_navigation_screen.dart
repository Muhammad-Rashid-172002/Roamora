import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../chat/presentation/chat_screen.dart';
import '../../social/presentation/public_profile_screen.dart';
import 'screens/local_discover_screen.dart';
import 'screens/local_home_screen.dart';
import 'screens/local_messages_screen.dart';
import 'screens/local_profile_screen.dart';
import 'screens/local_requests_screen.dart';
import 'widgets/local_bottom_nav.dart';

class LocalMainNavigationScreen extends StatefulWidget {
  const LocalMainNavigationScreen({super.key});

  @override
  State<LocalMainNavigationScreen> createState() =>
      _LocalMainNavigationScreenState();
}

class _LocalMainNavigationScreenState
    extends State<LocalMainNavigationScreen> {
  int _currentIndex = 0;

  void _setTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      LocalHomeScreen(
        onTravelerTap: _openTraveler,
        onViewAllTravelers: () => _setTab(1),
        onViewAllRequests: () => _setTab(2),
      ),
      LocalDiscoverScreen(onTravelerTap: _openTraveler),
      LocalRequestsScreen(),
      LocalMessagesScreen(
        onConversationTap: (conversationId) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                conversationId: conversationId,
              ),
            ),
          );
        },
      ),
      LocalProfileScreen(
        onSwitchToTraveler: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Mode switching should be confirmed and updated server-side.',
              ),
            ),
          );
        },
        onEditProfile: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile editing will use the profile repository.'),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: LocalBottomNav(
        currentIndex: _currentIndex,
        onTap: _setTab,
      ),
    );
  }

  void _openTraveler(String userId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PublicProfileScreen(userId: userId),
      ),
    );
  }
}
