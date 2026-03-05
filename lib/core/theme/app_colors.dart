import 'package:flutter/material.dart';

/// KindRead color palette — designed for accessibility and reduced visual stress.
class AppColors {
  AppColors._();

  // ── Main backgrounds ──
  static const Color background = Color(0xFFFFF8F0); // Warm cream
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF); // Cards, modals

  // ── Primary Blue ──
  static const Color primary = Color(0xFF4A8FE7);
  static const Color primaryLight = Color(0xFFD6E9FF);
  static const Color primaryDark = Color(0xFF3672C0);

  // ── Secondary Orange ──
  static const Color secondary = Color(0xFFFFB347);
  static const Color secondaryLight = Color(0xFFFFF0D6);

  // ── Green (success) ──
  static const Color green = Color(0xFF6BCB77);
  static const Color greenLight = Color(0xFFDFFAE3);

  // ── Red (gentle error) ──
  static const Color red = Color(0xFFE57373);
  static const Color redLight = Color(0xFFFFE0E0);

  // ── Text ──
  static const Color textDark = Color(0xFF2D2D2D); // Never pure black
  static const Color textSoft = Color(0xFF6B6B6B);
  static const Color textHint = Color(0xFF9E9E9E);

  // ── Accessibility background options ──
  static const Color bgCream = Color(0xFFFFF8F0);
  static const Color bgYellow = Color(0xFFFFFDE7);
  static const Color bgBlue = Color(0xFFE3F2FD);
  static const Color bgWhite = Color(0xFFFFFFFF);

  // ── Sidebar ──
  static const Color sidebarBg = Color(0xFF2D2D2D);
  static const Color sidebarText = Color(0xFFBDBDBD);
  static const Color sidebarActive = Color(0xFF4A8FE7);

  // ── Misc ──
  static const Color divider = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x33000000);

  /// Background color options for accessibility
  static const Map<String, Color> accessibilityBackgrounds = {
    'Cream': bgCream,
    'Soft Yellow': bgYellow,
    'Soft Blue': bgBlue,
    'White': bgWhite,
  };
}
