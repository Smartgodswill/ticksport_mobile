import 'package:flutter/material.dart';

abstract final class AppColors {
  // ─── Brand Primary (Monochrome Titanium / White) ─────────────────────────────
  static const Color brandBlue = Color(0xFFFFFFFF);
  static const Color brandBlueLight = Color(0xFFE4E4E7);
  static const Color brandBlueDark = Color(0xFF71717A);
  static const Color brandBlueSurface = Color(0xFF1F1F23);

  // ─── Neutrals ───────────────────────────────────────────────────────────────
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // ─── Dark Theme Backgrounds (Gray & Black Palette) ──────────────────────────
  static const Color darkBg = Color(0xFF09090B);
  static const Color darkSurface = Color(0xFF141417);
  static const Color darkElevated = Color(0xFF1F1F23);
  static const Color darkBorder = Color(0xFF27272A);
  static const Color darkOverlay = Color(0xFF3F3F46);

  // ─── Light Theme Backgrounds ────────────────────────────────────────────────
  static const Color lightBg = Color(0xFFF4F4F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFE4E4E7);
  static const Color lightBorder = Color(0xFFD4D4D8);
  static const Color lightOverlay = Color(0xFFA1A1AA);

  // ─── Text – Dark Theme ──────────────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFFAFAFA);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextTertiary = Color(0xFF71717A);
  static const Color darkTextDisabled = Color(0xFF52525B);

  // ─── Text – Light Theme ─────────────────────────────────────────────────────
  static const Color lightTextPrimary = Color(0xFF09090B);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextTertiary = Color(0xFF71717A);
  static const Color lightTextDisabled = Color(0xFFA1A1AA);

  // ─── Semantic Accents ──────────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color error = Color(0xFFF43F5E);
  static const Color errorLight = Color(0xFFFB7185);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color info = Color(0xFF38BDF8);
  static const Color infoLight = Color(0xFF7DD3FC);

  // ─── Sport League Accents (Sleek Matte Accents) ───────────────────────────
  static const Color nfl = Color(0xFFEF4444);
  static const Color nba = Color(0xFFF97316);
  static const Color mlb = Color(0xFF3B82F6);
  static const Color nhl = Color(0xFFE4E4E7);
  static const Color soccer = Color(0xFF10B981);

  // ─── Win Probability ────────────────────────────────────────────────────────
  static const Color winHigh = Color(0xFF10B981);
  static const Color winMid = Color(0xFFF59E0B);
  static const Color winLow = Color(0xFFF43F5E);

  // ─── Gradients (Monochrome Dark & Metallic) ─────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFA1A1AA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF1F1F23), Color(0xFF141417)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient blueOverlayGradient = LinearGradient(
    colors: [Color(0xFF27272A), Color(0x0027272A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
