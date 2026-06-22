import 'package:flutter/material.dart';

/// Immutable snapshot of all user-level app settings.
class AppDataState {
  final ThemeMode themeMode;
  final bool biometricsEnabled;
  final bool notificationsEnabled;
  final bool onboardingCompleted;
  final String selectedSport;
  final String oddsFormat;

  const AppDataState({
    required this.themeMode,
    required this.biometricsEnabled,
    required this.notificationsEnabled,
    required this.onboardingCompleted,
    required this.selectedSport,
    required this.oddsFormat,
  });

  /// Sensible defaults for a brand-new install.
  const AppDataState.defaults()
      : themeMode = ThemeMode.dark,
        biometricsEnabled = false,
        notificationsEnabled = true,
        onboardingCompleted = false,
        selectedSport = 'ALL',
        oddsFormat = 'american';

  AppDataState copyWith({
    ThemeMode? themeMode,
    bool? biometricsEnabled,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
    String? selectedSport,
    String? oddsFormat,
  }) {
    return AppDataState(
      themeMode: themeMode ?? this.themeMode,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      selectedSport: selectedSport ?? this.selectedSport,
      oddsFormat: oddsFormat ?? this.oddsFormat,
    );
  }
}
