import 'package:flutter/material.dart';

/// Custom color palette for the Fake Step Detector app.
///
/// Premium dark theme with deep blue/purple gradients and glassmorphism effects.
class AppColors {
  AppColors._();

  // ── Background ─────────────────────────────────────────────
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceLight = Color(0xFF334155);
  static const Color surfaceElevated = Color(0xFF1E293B);
  static const Color cardBackground = Color(0x331E293B); // 20% opacity for glass

  // ── Primary Gradient ───────────────────────────────────────
  static const Color primaryBlue = Color(0xFF6366F1);
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color primaryLight = Color(0xFFA78BFA);

  // ── Accent ─────────────────────────────────────────────────
  static const Color accent = Color(0xFF38BDF8);
  static const Color accentDark = Color(0xFF0EA5E9);

  // ── Text ───────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textTertiary = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF475569);

  // ── Risk Colors ────────────────────────────────────────────
  static const Color riskGreen = Color(0xFF22C55E);
  static const Color riskYellow = Color(0xFFEAB308);
  static const Color riskOrange = Color(0xFFF97316);
  static const Color riskRed = Color(0xFFEF4444);

  // ── Risk Colors (Light variants for backgrounds) ───────────
  static const Color riskGreenLight = Color(0x3322C55E);
  static const Color riskYellowLight = Color(0x33EAB308);
  static const Color riskOrangeLight = Color(0x33F97316);
  static const Color riskRedLight = Color(0x33EF4444);

  // ── Status ─────────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);

  // ── Permission Status ──────────────────────────────────────
  static const Color permissionGranted = Color(0xFF22C55E);
  static const Color permissionDenied = Color(0xFFEF4444);
  static const Color permissionPending = Color(0xFFEAB308);

  // ── Glass Effect ───────────────────────────────────────────
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassBackground = Color(0x1AFFFFFF); // 10% white
  static const Color glassShadow = Color(0x33000000);

  // ── Gradients ──────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, primaryPurple],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F172A),
      Color(0xFF1E293B),
      Color(0xFF0F172A),
    ],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x1A6366F1),
      Color(0x0D8B5CF6),
    ],
  );

  static const LinearGradient riskGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
  );

  static const LinearGradient riskRedGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
  );

  /// Returns the risk color for a given composite score.
  static Color riskColorFromScore(int score) {
    if (score < 30) return riskGreen;
    if (score < 60) return riskYellow;
    if (score < 85) return riskOrange;
    return riskRed;
  }

  /// Returns the light risk color for backgrounds.
  static Color riskColorLightFromScore(int score) {
    if (score < 30) return riskGreenLight;
    if (score < 60) return riskYellowLight;
    if (score < 85) return riskOrangeLight;
    return riskRedLight;
  }

  /// Returns risk label string from score.
  static String riskLabelFromScore(int score) {
    if (score < 30) return 'Clean';
    if (score < 60) return 'Suspicious';
    if (score < 85) return 'Flagged';
    return 'Critical';
  }
}
