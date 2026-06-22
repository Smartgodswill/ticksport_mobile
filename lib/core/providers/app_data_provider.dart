import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cache/cache_manager.dart';
import 'app_data_state.dart';

class AppDataNotifier extends Notifier<AppDataState> {
  @override
  AppDataState build() {
    final cache = CacheManager();
    return AppDataState(
      themeMode: cache.getThemeMode(),
      biometricsEnabled: cache.getBiometrics(),
      notificationsEnabled: cache.getNotifications(),
      onboardingCompleted: cache.isOnboardingCompleted(),
      selectedSport: cache.getSelectedSport(),
      oddsFormat: cache.getOddsFormat(),
    );
  }

  // ─── Updaters — mutate state and persist to cache ─────────────────────────

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await CacheManager().saveThemeMode(mode);
  }

  Future<void> setBiometrics({required bool enabled}) async {
    state = state.copyWith(biometricsEnabled: enabled);
    await CacheManager().saveBiometrics(enabled: enabled);
  }

  Future<void> setNotifications({required bool enabled}) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await CacheManager().saveNotifications(enabled: enabled);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await CacheManager().setOnboardingCompleted();
  }

  Future<void> setSelectedSport(String sport) async {
    state = state.copyWith(selectedSport: sport);
    await CacheManager().saveSelectedSport(sport);
  }

  Future<void> setOddsFormat(String format) async {
    state = state.copyWith(oddsFormat: format);
    await CacheManager().saveOddsFormat(format);
  }
}

final appDataProvider = NotifierProvider<AppDataNotifier, AppDataState>(
  AppDataNotifier.new,
);
