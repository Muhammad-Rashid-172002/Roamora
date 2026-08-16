import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../local_navigation/presentation/local_main_navigation_screen.dart';
import '../../main_navigation/presentation/main_navigation_screen.dart';
import '../../user_onboarding/presentation/user_onboarding_screen.dart';
import '../../user_onboarding/presentation/verification_pending_screen.dart';
import '../data/auth_service.dart';
import 'login_screen.dart';

class AuthGateway extends StatelessWidget {
  AuthGateway({
    super.key,
    AuthService? authService,
    FirebaseFirestore? firestore,
  })  : _authService = authService ?? AuthService(),
        _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _GatewayLoadingScreen();
        }

        final user = authSnapshot.data;
        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _firestore
              .collection(FirestorePaths.users)
              .doc(user.uid)
              .snapshots(),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _GatewayLoadingScreen();
            }

            if (profileSnapshot.hasError) {
              return _GatewayErrorScreen(
                message: 'We could not load your Roamora account.',
                onRetry: () {},
              );
            }

            final document = profileSnapshot.data;
            final data = document?.data();

            if (document == null || !document.exists || data == null) {
              return _userOnboarding(context);
            }

            final profileSetupCompleted =
                data['profileSetupCompleted'] as bool? ?? false;
            final onboardingCompleted =
                data['onboardingCompleted'] as bool? ?? false;
            final verificationStatus =
                data['verificationStatus'] as String? ?? 'not_submitted';
            final role = data['role'] as String?;

            if (!profileSetupCompleted ||
                verificationStatus == 'not_submitted') {
              return _userOnboarding(context);
            }

            if (verificationStatus == 'pending' ||
                verificationStatus == 'rejected' ||
                !onboardingCompleted) {
              return VerificationPendingScreen(
                // AuthGateway itself listens to users/{uid}. When the admin
                // approves the account, this widget is automatically replaced
                // by the correct Traveler or Local main navigation.
                onTravelerApproved: () {},
                onLocalApproved: () {},
                onRejected: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _userOnboarding(context),
                    ),
                  );
                },
              );
            }

            if (verificationStatus != 'approved') {
              return const _GatewayErrorScreen(
                message:
                    'Your account is currently unavailable. Please contact Roamora support.',
              );
            }

            if (role == 'local') {
              return const LocalMainNavigationScreen();
            }

            return const MainNavigationScreen();
          },
        );
      },
    );
  }

  Widget _userOnboarding(BuildContext context) {
    return UserOnboardingScreen(
      onTravelerApproved: () {},
      onLocalApproved: () {},
    );
  }
}

class _GatewayLoadingScreen extends StatelessWidget {
  const _GatewayLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _GatewayErrorScreen extends StatelessWidget {
  const _GatewayErrorScreen({
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: AppColors.error,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
