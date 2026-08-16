import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/user_onboarding_repository.dart';

class VerificationPendingScreen extends StatefulWidget {
  const VerificationPendingScreen({
    super.key,
    required this.onTravelerApproved,
    required this.onLocalApproved,
    required this.onRejected,
  });

  final VoidCallback onTravelerApproved;
  final VoidCallback onLocalApproved;
  final VoidCallback onRejected;

  @override
  State<VerificationPendingScreen> createState() =>
      _VerificationPendingScreenState();
}

class _VerificationPendingScreenState
    extends State<VerificationPendingScreen> {
  final _repository = UserOnboardingRepository();
  bool _navigated = false;

  void _handleState(VerificationReviewState state) {
    if (_navigated) return;

    if (state.status == 'approved') {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (state.role == 'local') {
          widget.onLocalApproved();
        } else {
          widget.onTravelerApproved();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<VerificationReviewState>(
          stream: _repository.watchVerificationState(),
          builder: (context, snapshot) {
            final state = snapshot.data ??
                const VerificationReviewState(
                  role: null,
                  status: 'pending',
                  rejectionReason: null,
                );

            _handleState(state);

            final rejected = state.status == 'rejected';

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: rejected
                              ? AppColors.errorBackground
                              : AppColors.softOrange,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(
                          rejected
                              ? Icons.error_outline_rounded
                              : Icons.verified_user_outlined,
                          color:
                              rejected ? AppColors.error : AppColors.primary,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        rejected
                            ? 'Verification needs attention'
                            : 'Your verification is under review',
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
                        rejected
                            ? (state.rejectionReason ??
                                'Please review your identity details and submit again.')
                            : 'Roamora is reviewing your National ID card and live selfie. You’ll enter the app automatically after approval.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _StatusRow(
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
                        completed: state.status == 'approved',
                        pending: state.status == 'pending',
                        rejected: rejected,
                      ),
                      if (rejected) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            onPressed: widget.onRejected,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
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
                      const SizedBox(height: 20),
                      const Text(
                        'Keep this screen open or come back later. Your status updates in real time.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.8,
                          height: 1.4,
                        ),
                      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 21),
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
