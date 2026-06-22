abstract final class CacheKeys {
  // ─── SharedPreferences (non-sensitive) ─────────────────────────────────────
  static const String isDarkMode = 'is_dark_mode';
  static const String useSystemTheme = 'use_system_theme';
  static const String biometricsEnabled = 'biometrics_enabled';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String selectedSport = 'selected_sport';
  static const String oddsFormat = 'odds_format';

  // ─── FlutterSecureStorage (sensitive) ──────────────────────────────────────
  static const String jwt = 'jwt';
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String tokenExpiryTime = 'token_expiry_time';
  static const String userData = 'user_data';
  static const String userId = 'user_id';
  static const String email = 'email';
  static const String fcmToken = 'fcm_token';
}
