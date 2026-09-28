class WeeklyRewardActiveResponse {
  final bool hasReward;
  final bool isPro;
  final String? message;
  final WeeklyRewardDropModel? reward;

  WeeklyRewardActiveResponse({
    required this.hasReward,
    required this.isPro,
    this.message,
    this.reward,
  });

  factory WeeklyRewardActiveResponse.fromJson(Map<String, dynamic> json) {
    return WeeklyRewardActiveResponse(
      hasReward: json['hasReward'] == true,
      isPro: json['isPro'] == true,
      message: json['message'] as String?,
      reward: json['reward'] != null
          ? WeeklyRewardDropModel.fromJson(json['reward'] as Map<String, dynamic>)
          : null,
    );
  }
}

class WeeklyRewardDropModel {
  final String id;
  final int weekNumber;
  final int year;
  final String chestTier; // TOTW, GOLD, SILVER, BRONZE
  final int coinsReward; // 200 for Gold/TOTW, 0 for others
  final String status;
  final FUTCardModel card;
  final DateTime? expiresAt;
  final DateTime? claimedAt;

  WeeklyRewardDropModel({
    required this.id,
    required this.weekNumber,
    required this.year,
    required this.chestTier,
    required this.coinsReward,
    required this.status,
    required this.card,
    this.expiresAt,
    this.claimedAt,
  });

  bool get isGoldTier => chestTier == 'GOLD' || chestTier == 'TOTW';

  factory WeeklyRewardDropModel.fromJson(Map<String, dynamic> json) {
    return WeeklyRewardDropModel(
      id: json['id']?.toString() ?? '',
      weekNumber: json['weekNumber'] as int? ?? 0,
      year: json['year'] as int? ?? 0,
      chestTier: json['chestTier']?.toString() ?? 'BRONZE',
      coinsReward: json['coinsReward'] as int? ?? 0,
      status: json['status']?.toString() ?? 'UNCLAIMED',
      card: FUTCardModel.fromJson((json['card'] as Map<String, dynamic>?) ?? {}),
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString())
          : null,
      claimedAt: json['claimedAt'] != null
          ? DateTime.tryParse(json['claimedAt'].toString())
          : null,
    );
  }
}

class FUTCardModel {
  final int ovrRating;
  final String rankTitle;
  final int? rankPosition;
  final String displayName;
  final String? avatarUrl;
  final FUTStatsModel stats;

  FUTCardModel({
    required this.ovrRating,
    required this.rankTitle,
    this.rankPosition,
    required this.displayName,
    this.avatarUrl,
    required this.stats,
  });

  factory FUTCardModel.fromJson(Map<String, dynamic> json) {
    return FUTCardModel(
      ovrRating: json['ovrRating'] as int? ?? 85,
      rankTitle: json['rankTitle']?.toString() ?? 'Pro Tactician',
      rankPosition: json['rankPosition'] as int?,
      displayName: json['displayName']?.toString() ?? 'Pro Tactician',
      avatarUrl: json['avatarUrl'] as String?,
      stats: FUTStatsModel.fromJson((json['stats'] as Map<String, dynamic>?) ?? {}),
    );
  }
}

class FUTStatsModel {
  final int acc;
  final int win;
  final int str;
  final int fiq;
  final int pts;
  final int mvp;

  FUTStatsModel({
    required this.acc,
    required this.win,
    required this.str,
    required this.fiq,
    required this.pts,
    required this.mvp,
  });

  factory FUTStatsModel.fromJson(Map<String, dynamic> json) {
    return FUTStatsModel(
      acc: json['acc'] as int? ?? 75,
      win: json['win'] as int? ?? 0,
      str: json['str'] as int? ?? 0,
      fiq: json['fiq'] as int? ?? 80,
      pts: json['pts'] as int? ?? 0,
      mvp: json['mvp'] as int? ?? 0,
    );
  }
}

class ClaimWeeklyRewardResponse {
  final bool success;
  final String message;
  final String rewardId;
  final int coinsAwarded;
  final int? newCoinBalance;
  final FUTCardModel card;

  ClaimWeeklyRewardResponse({
    required this.success,
    required this.message,
    required this.rewardId,
    required this.coinsAwarded,
    this.newCoinBalance,
    required this.card,
  });

  factory ClaimWeeklyRewardResponse.fromJson(Map<String, dynamic> json) {
    return ClaimWeeklyRewardResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      rewardId: json['rewardId']?.toString() ?? '',
      coinsAwarded: json['coinsAwarded'] as int? ?? 0,
      newCoinBalance: json['newCoinBalance'] as int?,
      card: FUTCardModel.fromJson((json['card'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
