abstract final class ApiConstants {
  static const String configVersion = '/config/version';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 60);

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // User
  static const String userStatus = '/users/status';
  static const String userMe = '/users/me';

  // Matches
  static const String matches = '/matches';
  static const String liveMatches = '/matches/live';
  static const String fixtures = '/matches/fixtures';
  static const String highlights = '/matches/highlights';

  // Coins
  static const String coinBalance = '/coins/balance';
  static const String coinPackages = '/coins/packages';
  static const String coinBuy = '/coins/buy';
  static const String coinTransactions = '/coins/transactions';
  static const String coinTransactionsMerged = '/coins/transactions/merged';
  static const String coinTransactionDetail = '/coins/transactions';

  // Predictions / AI
  static const String predictions = '/predictions';
  static const String aiPredictions = '/ai-predictions';
  static const String subscriptionPlans = '/subscriptions/plans';

  // Subscriptions (IAP)
  static const String subscriptionActivate = '/subscriptions/activate';

  // Coins (IAP) — backend verifies purchase token with Google Play before crediting
  static const String coinVerifyIap = '/coins/verify-purchase';

  // World Cup
  static const String worldCupGroups = '/world-cup/groups';

  // Avatars
  static const String avatarList = '/users/avatars';
  static const String avatarUpdate = '/users/avatar';
  static const String registerFcmToken = '/users/fcm-token';

  // Marketplace
  static const String marketplaceItems = '/marketplace/items';
  static const String marketplacePurchase = '/marketplace/purchase';

  // Spin Game
  static const String spin = '/spin';
  static const String spinHistory = '/spin/history';
  static const String spinHistoryAll = '/spin/history/all';
  static const String spinBalance = '/user/balance';
  static const String adReward = '/coins/ad-reward';
  static const String coinsPurchase = '/coins/purchase';
  static const String coinsConvert = '/coins/convert';
  static const String adminPool = '/admin/pool';
  static const String useBubbles = '/use-bubbles';

  // Penalty Shootout Game
  static const String penaltyStatus = '/penalty/status';
  static const String penaltyShoot = '/penalty/shoot';
}
