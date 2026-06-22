abstract final class AppConstants {
  static const String appName = 'TickSport';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 20;

  // Cache durations
  static const Duration shortCache = Duration(minutes: 5);
  static const Duration mediumCache = Duration(hours: 1);
  static const Duration longCache = Duration(hours: 24);

  // Supported sports
  static const List<String> supportedSports = ['ALL', 'NFL', 'NBA', 'MLB', 'NHL', 'SOCCER'];

  // Subscription plan IDs
  static const String weeklyPlanId = 'ticksport_weekly';
  static const String monthlyPlanId = 'ticksport_monthly';
  static const String yearlyPlanId = 'ticksport_yearly';
}
