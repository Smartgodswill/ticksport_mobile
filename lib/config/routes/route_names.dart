abstract final class RouteNames {
  // Auth
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forceUpdate = '/force-update';

  // Main shell
  static const String home = '/home';
  static const String predictions = '/predictions';
  static const String transactions = '/transactions';
  static const String transactionDetails = '/transactions/:id';
  static const String marketplace = '/marketplace';
  static const String matches = '/matches';
  static const String matchDetail = '/matches/:id';
  static const String game = '/game';
  static const String spinGame = '/game/spinner';
  static const String spinHistory = '/game/spinner/history';
  static const String managerGame = '/game/manager';
  static const String matchPredictor = '/game/match-predictor';

  // News
  static const String newsDetail = '/news/detail';
  static const String tournaments = '/tournaments';

  // Profile & Settings
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String subscription = '/subscription';
  static const String packages = '/packages';
  static const String leaderboard = '/leaderboard';
  static const String rewards = '/rewards';
}
