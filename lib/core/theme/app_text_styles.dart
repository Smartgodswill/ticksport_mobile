import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// TickSport typography system.
/// Scale follows 4pt grid. Inter is the brand typeface.
abstract final class AppTextStyles {
  static TextStyle _base({
    required double size,
    required FontWeight weight,
    double? height,
    double letterSpacing = 0,
    Color? color,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );

  // ─── Display ────────────────────────────────────────────────────────────────
  static TextStyle displayLarge = _base(
    size: 48,
    weight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.5,
  );

  static TextStyle displayMedium = _base(
    size: 36,
    weight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -1.0,
  );

  static TextStyle displaySmall = _base(
    size: 28,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  // ─── Headline ───────────────────────────────────────────────────────────────
  static TextStyle headlineLarge = _base(
    size: 24,
    weight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
  );

  static TextStyle headlineMedium = _base(
    size: 20,
    weight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
  );

  static TextStyle headlineSmall = _base(
    size: 18,
    weight: FontWeight.w600,
    height: 1.33,
  );

  // ─── Title ──────────────────────────────────────────────────────────────────
  static TextStyle titleLarge = _base(
    size: 16,
    weight: FontWeight.w600,
    height: 1.4,
  );

  static TextStyle titleMedium = _base(
    size: 15,
    weight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
  );

  static TextStyle titleSmall = _base(
    size: 14,
    weight: FontWeight.w500,
    height: 1.43,
    letterSpacing: 0.1,
  );

  // ─── Body ───────────────────────────────────────────────────────────────────
  static TextStyle bodyLarge = _base(
    size: 16,
    weight: FontWeight.w400,
    height: 1.5,
  );

  static TextStyle bodyMedium = _base(
    size: 14,
    weight: FontWeight.w400,
    height: 1.5,
  );

  static TextStyle bodySmall = _base(
    size: 12,
    weight: FontWeight.w400,
    height: 1.5,
  );

  // ─── Label ──────────────────────────────────────────────────────────────────
  static TextStyle labelLarge = _base(
    size: 14,
    weight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static TextStyle labelMedium = _base(
    size: 12,
    weight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  static TextStyle labelSmall = _base(
    size: 11,
    weight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  // ─── Sport-Specific ─────────────────────────────────────────────────────────

  /// Big score numbers (e.g. "21  17")
  static TextStyle scoreDisplay = _base(
    size: 32,
    weight: FontWeight.w800,
    letterSpacing: -1,
  );

  /// Odds / spread values (e.g. "-3.5", "+04 2:34")
  static TextStyle oddsValue = _base(
    size: 15,
    weight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.brandGreen,
  );

  /// Win probability percentage
  static TextStyle probabilityLabel = _base(
    size: 13,
    weight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  /// CTA button text
  static TextStyle buttonLarge = _base(
    size: 16,
    weight: FontWeight.w700,
    letterSpacing: 0.2,
  );

  static TextStyle buttonMedium = _base(
    size: 14,
    weight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  /// Tag / badge / chip
  static TextStyle chip = _base(
    size: 11,
    weight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  /// Sport category tab (ALL, NFL, NBA …)
  static TextStyle sportTab = _base(
    size: 12,
    weight: FontWeight.w700,
    letterSpacing: 1.0,
  );
}
