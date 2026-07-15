import 'package:flutter/material.dart';

abstract final class AppColors {
  // ─── Brand Primary (Cyber Blue / Cyan) ───────────────────────────────────────
  static const Color brandBlue = Color(0xFF00E5FF);
  static const Color brandBlueLight = Color(0xFF80FAFF);
  static const Color brandBlueDark = Color(0xFF00838F);
  static const Color brandBlueSurface = Color(0xFF001A1D);

  // ─── Neutrals ───────────────────────────────────────────────────────────────
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // ─── Dark Theme Backgrounds ─────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF040608);
  static const Color darkSurface = Color(0xFF0B0F14);
  static const Color darkElevated = Color(0xFF121820);
  static const Color darkBorder = Color(0xFF1E2836);
  static const Color darkOverlay = Color(0xFF263244);

  // ─── Light Theme Backgrounds ────────────────────────────────────────────────
  static const Color lightBg = Color(0xFFF4F6F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEDF0F5);
  static const Color lightBorder = Color(0xFFDDE1EA);
  static const Color lightOverlay = Color(0xFFE8ECF2);

  // ─── Text – Dark Theme ──────────────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF0F2F5);
  static const Color darkTextSecondary = Color(0xFF8B95A3);
  static const Color darkTextTertiary = Color(0xFF555E6B);
  static const Color darkTextDisabled = Color(0xFF3A414D);

  // ─── Text – Light Theme ─────────────────────────────────────────────────────
  static const Color lightTextPrimary = Color(0xFF0D1117);
  static const Color lightTextSecondary = Color(0xFF4A5568);
  static const Color lightTextTertiary = Color(0xFF8A96A8);
  static const Color lightTextDisabled = Color(0xFFBBC3CF);

  // ─── Semantic ───────────────────────────────────────────────────────────────
  static const Color success = Color.fromARGB(255, 0, 81, 210);
  static const Color successLight = Color.fromARGB(255, 0, 68, 255);
  static const Color error = Color(0xFFFF4757);
  static const Color errorLight = Color(0xFFFF6B7A);
  static const Color warning = Color(0xFFFFB800);
  static const Color warningLight = Color(0xFFFFCA3A);
  static const Color info = Color(0xFF3D9EFF);
  static const Color infoLight = Color(0xFF74B9FF);

  // ─── Sport League Accents ───────────────────────────────────────────────────
  static const Color nfl = Color(0xFFD50A0A);
  static const Color nba = Color(0xFFC9082A);
  static const Color mlb = Color(0xFF003087);
  static const Color nhl = Color(0xFF000000);
  static const Color soccer = Color(0xFFE53935);

  // ─── Win Probability ────────────────────────────────────────────────────────
  static const Color winHigh = Color(0xFF0055FF);
  static const Color winMid = Color(0xFFFFB800);
  static const Color winLow = Color(0xFFFF4757);

  // ─── Gradients ──────────────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF00E5FF), Color(0xFF0072FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF121820), Color(0xFF0B0F14)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient blueOverlayGradient = LinearGradient(
    colors: [Color(0xFF00E5FF), Color(0x0000E5FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
