import 'package:flutter/material.dart';

/// Central color system for the entire Roamora application.
///
/// IMPORTANT:
/// Never hard-code UI colors inside screens/widgets.
/// Always use AppColors so the complete app can be re-themed from one place.
abstract final class AppColors {
  // ============================================================
  // BRAND
  // ============================================================

  static const Color primary = Color(0xFFD4662B);
  static const Color primaryDark = Color(0xFFB84F1E);
  static const Color primaryLight = Color(0xFFE98A58);

  static const Color secondary = Color(0xFF2F6F68);
  static const Color secondaryDark = Color(0xFF245852);
  static const Color secondaryLight = Color(0xFF72A69F);

  static const Color accent = Color(0xFFE7A84B);

  // ============================================================
  // BACKGROUNDS
  // ============================================================

  static const Color background = Color(0xFFF7F5F2);
  static const Color backgroundSecondary = Color(0xFFF1ECE7);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFFBF9F7);
  static const Color surfaceTertiary = Color(0xFFF3EFEB);

  static const Color elevatedSurface = Color(0xFFFFFFFF);

  // ============================================================
  // TEXT
  // ============================================================

  static const Color textPrimary = Color(0xFF211F1D);
  static const Color textSecondary = Color(0xFF756F6A);
  static const Color textTertiary = Color(0xFF9B9590);

  static const Color textDisabled = Color(0xFFB8B2AD);
  static const Color textInverse = Color(0xFFFFFFFF);

  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textLink = primary;

  // ============================================================
  // BORDER / DIVIDER
  // ============================================================

  static const Color border = Color(0xFFE7E0DA);
  static const Color borderLight = Color(0xFFF0EBE7);
  static const Color borderStrong = Color(0xFFD2CAC3);

  static const Color divider = Color(0xFFE9E3DE);

  // ============================================================
  // PRIMARY SOFT COLORS
  // ============================================================

  static const Color softOrange = Color(0xFFFCE9DD);
  static const Color softOrangeDark = Color(0xFFF7D4C0);

  static const Color softTeal = Color(0xFFE4F1EF);
  static const Color softBlue = Color(0xFFE8F1F8);
  static const Color softGreen = Color(0xFFE7F3EC);
  static const Color softRed = Color(0xFFFBE9E7);
  static const Color softYellow = Color(0xFFFFF3D9);
  static const Color softPurple = Color(0xFFF1EAF8);

  // ============================================================
  // STATUS COLORS
  // ============================================================

  static const Color success = Color(0xFF2D8A57);
  static const Color successDark = Color(0xFF216B42);
  static const Color successBackground = Color(0xFFE7F3EC);

  static const Color warning = Color(0xFFB7791F);
  static const Color warningDark = Color(0xFF8A5917);
  static const Color warningBackground = Color(0xFFFFF3D9);

  static const Color error = Color(0xFFC84B3A);
  static const Color errorDark = Color(0xFFA7372A);
  static const Color errorBackground = Color(0xFFFBE9E7);

  static const Color info = Color(0xFF3478A8);
  static const Color infoDark = Color(0xFF285E84);
  static const Color infoBackground = Color(0xFFE8F1F8);

  // ============================================================
  // BUTTONS
  // ============================================================

  static const Color buttonPrimary = primary;
  static const Color buttonPrimaryPressed = primaryDark;

  static const Color buttonSecondary = surface;
  static const Color buttonSecondaryPressed = surfaceTertiary;

  static const Color buttonDisabled = Color(0xFFE1DCD7);
  static const Color buttonDisabledText = Color(0xFFA9A29C);

  static const Color destructiveButton = error;

  // ============================================================
  // INPUT FIELDS
  // ============================================================

  static const Color inputBackground = surface;
  static const Color inputBorder = border;
  static const Color inputFocusedBorder = primary;

  static const Color inputText = textPrimary;
  static const Color inputHint = textTertiary;

  static const Color inputDisabledBackground = Color(0xFFF1EFED);

  // ============================================================
  // ICONS
  // ============================================================

  static const Color iconPrimary = textPrimary;
  static const Color iconSecondary = textSecondary;
  static const Color iconDisabled = textDisabled;

  static const Color iconOnPrimary = Colors.white;

  // ============================================================
  // NAVIGATION
  // ============================================================

  static const Color navigationBackground = surface;

  static const Color navigationSelected = primary;
  static const Color navigationUnselected = Color(0xFF918A84);

  static const Color navigationIndicator = softOrange;

  // ============================================================
  // CARDS
  // ============================================================

  static const Color cardBackground = surface;
  static const Color cardBorder = border;

  static const Color cardHighlighted = softOrange;

  // ============================================================
  // MAP
  // ============================================================

  static const Color mapMarkerPrimary = primary;
  static const Color mapMarkerSecondary = secondary;

  static const Color mapCluster = textPrimary;

  static const Color mapSelectedMarker = primaryDark;

  static const Color mapUserLocation = Color(0xFF3478A8);

  // ============================================================
  // TRAVEL / TRIP STATUS
  // ============================================================

  static const Color tripUpcoming = Color(0xFF3478A8);
  static const Color tripActive = Color(0xFF2D8A57);
  static const Color tripCompleted = Color(0xFF756F6A);
  static const Color tripCancelled = error;

  // ============================================================
  // BOOKING STATUS
  // ============================================================

  static const Color bookingPending = warning;
  static const Color bookingConfirmed = success;
  static const Color bookingCompleted = secondary;
  static const Color bookingCancelled = error;
  static const Color bookingRefunded = Color(0xFF756F6A);

  // ============================================================
  // PAYMENT STATUS
  // ============================================================

  static const Color paymentPending = warning;
  static const Color paymentAuthorized = info;
  static const Color paymentPaid = success;
  static const Color paymentFailed = error;
  static const Color paymentRefunded = Color(0xFF756F6A);

  // ============================================================
  // GUIDE / VERIFICATION
  // ============================================================

  static const Color verified = Color(0xFF3478A8);
  static const Color guideVerified = Color(0xFF2D8A57);

  static const Color verificationPending = warning;
  static const Color verificationRejected = error;

  // ============================================================
  // RATINGS
  // ============================================================

  static const Color rating = Color(0xFFE7A84B);
  static const Color starActive = Color(0xFFE7A84B);
  static const Color starInactive = Color(0xFFD8D2CD);

  // ============================================================
  // CHAT
  // ============================================================

  static const Color chatBackground = background;

  static const Color messageSent = primary;
  static const Color messageReceived = surface;

  static const Color messageSentText = Colors.white;
  static const Color messageReceivedText = textPrimary;

  static const Color messageTimestamp = textTertiary;

  static const Color online = success;
  static const Color offline = textTertiary;

  // ============================================================
  // AI
  // ============================================================

  static const Color aiPrimary = Color(0xFF7A5AF8);
  static const Color aiSecondary = Color(0xFF4D8DFF);

  static const Color aiBackground = Color(0xFFF2EEFF);
  static const Color aiCard = Color(0xFFF8F6FF);

  // ============================================================
  // SOCIAL / CONNECTION
  // ============================================================

  static const Color traveler = Color(0xFF3478A8);
  static const Color local = Color(0xFF2F6F68);
  static const Color guide = primary;

  static const Color connectionPending = warning;
  static const Color connectionAccepted = success;

  // ============================================================
  // SAFETY
  // ============================================================

  static const Color safety = Color(0xFF2F6F68);
  static const Color safetyBackground = Color(0xFFE4F1EF);

  static const Color report = error;
  static const Color blocked = Color(0xFF6B6560);

  // ============================================================
  // NOTIFICATIONS
  // ============================================================

  static const Color notificationUnread = softOrange;
  static const Color notificationBadge = error;

  // ============================================================
  // FAVORITES
  // ============================================================

  static const Color favorite = Color(0xFFD94C5C);
  static const Color favoriteInactive = textSecondary;

  // ============================================================
  // SHIMMER / SKELETON
  // ============================================================

  static const Color shimmerBase = Color(0xFFEAE5E1);
  static const Color shimmerHighlight = Color(0xFFF6F3F0);

  // ============================================================
  // OVERLAYS
  // ============================================================

  static const Color overlay = Color(0x66000000);
  static const Color overlayLight = Color(0x33000000);
  static const Color overlayStrong = Color(0x99000000);

  // ============================================================
  // MODAL / BOTTOM SHEET
  // ============================================================

  static const Color modalBackground = surface;
  static const Color bottomSheetBackground = surface;

  static const Color dragHandle = Color(0xFFD2CCC7);

  // ============================================================
  // IMAGE PLACEHOLDER
  // ============================================================

  static const Color imagePlaceholder = Color(0xFFEDE8E4);

  // ============================================================
  // PRICE / MONEY
  // ============================================================

  static const Color price = textPrimary;
  static const Color discount = success;

  // ============================================================
  // TRANSPARENT
  // ============================================================

  static const Color transparent = Colors.transparent;
}