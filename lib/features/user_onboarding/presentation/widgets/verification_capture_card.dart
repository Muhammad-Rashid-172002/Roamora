import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationCaptureCard extends StatelessWidget {
  const VerificationCaptureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.file,
    required this.onCapture,
    this.loading = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final File? file;
  final VoidCallback onCapture;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final completed = file != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: loading ? null : onCapture,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: completed ? AppColors.success : AppColors.border,
                width: completed ? 1.4 : 1,
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: completed
                              ? AppColors.successBackground
                              : AppColors.softOrange,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          completed ? Icons.check_rounded : icon,
                          color: completed
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              completed
                                  ? 'Captured successfully. Tap to retake.'
                                  : subtitle,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.2,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (file != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AspectRatio(
                        aspectRatio: 16 / 8.5,
                        child: Image.file(
                          file!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: loading ? null : onCapture,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withValues(alpha: .55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: loading
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              completed
                                  ? Icons.refresh_rounded
                                  : Icons.camera_alt_rounded,
                            ),
                      label: Text(
                        loading
                            ? 'Opening camera...'
                            : completed
                                ? 'Retake'
                                : 'Capture',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
