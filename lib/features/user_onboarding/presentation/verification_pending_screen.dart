import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../local_navigation/presentation/local_main_navigation_screen.dart';
import '../../main_navigation/presentation/main_navigation_screen.dart';
import '../data/user_onboarding_repository.dart';

class VerificationPendingScreen extends StatefulWidget {
  const VerificationPendingScreen({
    super.key,
    this.onRejected,
  });

  final VoidCallback? onRejected;

  @override
  State<VerificationPendingScreen> createState() =>
      _VerificationPendingScreenState();
}

class _VerificationPendingScreenState
    extends State<VerificationPendingScreen> {
  final _repository = UserOnboardingRepository();

  bool _navigated = false;
  Timer? _navigationTimer;

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  void _handleVerificationState(VerificationReviewState state) {
    if (_navigated) return;

    if (state.status == 'approved') {
      _navigationTimer?.cancel();

      _navigationTimer = Timer(
        const Duration(seconds: 2),
        () {
          if (!mounted || _navigated) return;

          _navigateToMainScreen(state);
        },
      );
    }
  }

  void _navigateToMainScreen(VerificationReviewState state) {
    if (_navigated || !mounted) return;

    _navigated = true;
    _navigationTimer?.cancel();

    if (state.role == 'local') {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LocalMainNavigationScreen(),
        ),
        (route) => false,
      );

      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<VerificationReviewState>(
          stream: _repository.watchVerificationState(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _VerificationErrorView();
            }

            final state = snapshot.data ??
                const VerificationReviewState(
                  role: null,
                  status: 'pending',
                  rejectionReason: null,
                );

            final isPending = state.status == 'pending';
            final isApproved = state.status == 'approved';
            final isRejected = state.status == 'rejected';

            if (isApproved) {
              _handleVerificationState(state);
            } else {
              _navigationTimer?.cancel();
            }

            return Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      _buildStatusIcon(
                        approved: isApproved,
                        rejected: isRejected,
                      ),

                      const SizedBox(height: 26),

                      Text(
                        _title(
                          approved: isApproved,
                          rejected: isRejected,
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 27,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _description(
                          state: state,
                          approved: isApproved,
                          rejected: isRejected,
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 30),

                      const _StatusRow(
                        label: 'National ID front',
                        completed: true,
                      ),

                      const _StatusRow(
                        label: 'National ID back',
                        completed: true,
                      ),

                      const _StatusRow(
                        label: 'Live selfie',
                        completed: true,
                      ),

                      _StatusRow(
                        label: 'Admin review',
                        completed: isApproved,
                        pending: isPending,
                        rejected: isRejected,
                      ),

                      if (isApproved) ...[
                        const SizedBox(height: 24),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.successBackground,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: AppColors.success,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  state.role == 'local'
                                      ? 'Your Local account is verified. Roamora is preparing your Local dashboard.'
                                      : 'Your Traveler account is verified. Roamora is preparing your Traveler experience.',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    height: 1.45,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: () =>
                                _navigateToMainScreen(state),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                            ),
                            label: Text(
                              state.role == 'local'
                                  ? 'Continue to Local Home'
                                  : 'Continue to Roamora',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'You’ll continue automatically in a moment.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.8,
                          ),
                        ),
                      ],

                      if (isRejected) ...[
                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            onPressed: widget.onRejected,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text(
                              'Retry verification',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],

                      if (isPending) ...[
                        const SizedBox(height: 20),

                        const Text(
                          'Keep this screen open or come back later. Your verification status updates automatically in real time.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.8,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusIcon({
    required bool approved,
    required bool rejected,
  }) {
    final Color backgroundColor;
    final Color iconColor;
    final IconData icon;

    if (approved) {
      backgroundColor = AppColors.successBackground;
      iconColor = AppColors.success;
      icon = Icons.verified_rounded;
    } else if (rejected) {
      backgroundColor = AppColors.errorBackground;
      iconColor = AppColors.error;
      icon = Icons.error_outline_rounded;
    } else {
      backgroundColor = AppColors.softOrange;
      iconColor = AppColors.primary;
      icon = Icons.verified_user_outlined;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Icon(
        icon,
        color: iconColor,
        size: 44,
      ),
    );
  }

  String _title({
    required bool approved,
    required bool rejected,
  }) {
    if (approved) {
      return 'You’re verified!';
    }

    if (rejected) {
      return 'Verification needs attention';
    }

    return 'Your verification is under review';
  }

  String _description({
    required VerificationReviewState state,
    required bool approved,
    required bool rejected,
  }) {
    if (approved) {
      return state.role == 'local'
          ? 'Your identity has been approved. You can now enter Roamora as a verified Local.'
          : 'Your identity has been approved. You can now start exploring Roamora as a verified Traveler.';
    }

    if (rejected) {
      return state.rejectionReason ??
          'Please review your identity details and submit your verification again.';
    }

    return 'Roamora is reviewing your National ID card and live selfie. You’ll enter the app automatically after approval.';
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.completed,
    this.pending = false,
    this.rejected = false,
  });

  final String label;
  final bool completed;
  final bool pending;
  final bool rejected;

  @override
  Widget build(BuildContext context) {
    final color = rejected
        ? AppColors.error
        : completed
            ? AppColors.success
            : pending
                ? AppColors.warning
                : AppColors.textSecondary;

    final icon = rejected
        ? Icons.close_rounded
        : completed
            ? Icons.check_rounded
            : pending
                ? Icons.schedule_rounded
                : Icons.circle_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: completed
              ? color.withValues(alpha: .35)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          Text(
            rejected
                ? 'Rejected'
                : completed
                    ? 'Complete'
                    : pending
                        ? 'Pending'
                        : 'Waiting',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationErrorView extends StatelessWidget {
  const _VerificationErrorView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.error,
            ),

            const SizedBox(height: 16),

            const Text(
              'Unable to check verification status',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Check your internet connection. Roamora will automatically reconnect to the verification service.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}