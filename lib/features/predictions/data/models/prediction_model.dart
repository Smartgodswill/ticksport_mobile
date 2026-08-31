class PredictionModel {
  final String id;
  final String userId;
  final String match;
  final String prediction;
  final int coinsStaked;
  final DateTime createdAt;
  final String status;
  final int? coinsWon;
  final double? odds;
  final int? fixtureId;
  final String? homeTeamName;
  final String? awayTeamName;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int? potentialReturn;
  final DateTime? matchDate;
  final String? matchStatus;
  final int? homeScore;
  final int? awayScore;
  final String? title;
  final String? subtitle;
  final String? type;
  final String? dateRange;
  final String? firstKickoffTime;
  final String? finalPayoutTime;
  final int? jackpotPrize;
  final List<String>? clubLogos;
  final int? correctCount;
  final int? totalMatches;
  final List<dynamic>? fixtures;
  final Map<String, dynamic>? gradeBreakdown;
  final Map<String, dynamic>? metadata;

  PredictionModel({
    required this.id,
    required this.userId,
    required this.match,
    required this.prediction,
    required this.coinsStaked,
    required this.createdAt,
    this.status = "PENDING",
    this.coinsWon,
    this.odds,
    this.fixtureId,
    this.homeTeamName,
    this.awayTeamName,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.potentialReturn,
    this.matchDate,
    this.matchStatus,
    this.homeScore,
    this.awayScore,
    this.title,
    this.subtitle,
    this.type,
    this.dateRange,
    this.firstKickoffTime,
    this.finalPayoutTime,
    this.jackpotPrize,
    this.clubLogos,
    this.correctCount,
    this.totalMatches,
    this.fixtures,
    this.gradeBreakdown,
    this.metadata,
  });

  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    final meta = (json["metadata"] as Map<String, dynamic>?) ?? {};
    final double? parsedOdds = (json["odds"] as num?)?.toDouble() ?? (meta["odds"] as num?)?.toDouble();
    final int? parsedFixtureId = json["fixtureId"] as int? ?? meta["fixtureId"] as int?;

    String? homeName;
    String? homeLogo;
    if (json["homeTeam"] != null) {
      final ht = json["homeTeam"] as Map<String, dynamic>;
      homeName = ht["name"] as String?;
      homeLogo = ht["logo"] as String?;
    }

    String? awayName;
    String? awayLogo;
    if (json["awayTeam"] != null) {
      final at = json["awayTeam"] as Map<String, dynamic>;
      awayName = at["name"] as String?;
      awayLogo = at["logo"] as String?;
    }

    final matchDateStr = json["matchDate"] as String?;
    final parsedMatchDate = matchDateStr != null ? DateTime.tryParse(matchDateStr) : null;

    final rawLogos = (json["clubLogos"] as List<dynamic>?) ?? (meta["clubLogos"] as List<dynamic>?);
    final List<String>? clubLogos = rawLogos?.map((e) => e.toString()).toList();

    return PredictionModel(
      id: json["id"] as String? ?? "",
      userId: json["userId"] as String? ?? json["user_id"] as String? ?? "",
      match: json["match"] as String? ?? "",
      prediction: json["prediction"] as String? ?? "",
      coinsStaked: json["coinsStaked"] as int? ?? json["coins_staked"] as int? ?? (meta["coinsStaked"] as int? ?? 0),
      createdAt: DateTime.tryParse(json["createdAt"] as String? ?? json["created_at"] as String? ?? "") ?? DateTime.now(),
      status: (json["status"] as String? ?? "PENDING").toUpperCase(),
      coinsWon: json["coinsWon"] as int? ?? json["coins_won"] as int? ?? meta["coinsWon"] as int?,
      odds: parsedOdds,
      fixtureId: parsedFixtureId,
      homeTeamName: homeName,
      awayTeamName: awayName,
      homeTeamLogo: homeLogo,
      awayTeamLogo: awayLogo,
      potentialReturn: json["potentialReturn"] as int?,
      matchDate: parsedMatchDate,
      matchStatus: json["matchStatus"] as String?,
      homeScore: json["homeScore"] as int?,
      awayScore: json["awayScore"] as int?,
      title: json["title"] as String? ?? meta["roomTitle"] as String?,
      subtitle: json["subtitle"] as String? ?? meta["roomSubtitle"] as String?,
      type: json["type"] as String? ?? meta["type"] as String?,
      dateRange: json["dateRange"] as String? ?? meta["dateRange"] as String?,
      firstKickoffTime: json["firstKickoffTime"] as String? ?? meta["firstKickoffTime"] as String?,
      finalPayoutTime: json["finalPayoutTime"] as String? ?? meta["finalPayoutTime"] as String?,
      jackpotPrize: json["jackpotPrize"] as int? ?? (meta["jackpotPrize"] as num?)?.toInt(),
      clubLogos: clubLogos,
      correctCount: json["correctCount"] as int? ?? meta["correctCount"] as int?,
      totalMatches: json["totalMatches"] as int? ?? meta["totalMatches"] as int? ?? 5,
      fixtures: (json["fixtures"] as List<dynamic>?) ?? (meta["fixtures"] as List<dynamic>?),
      gradeBreakdown: (json["gradeBreakdown"] as Map<String, dynamic>?) ?? (meta["gradeBreakdown"] as Map<String, dynamic>?),
      metadata: meta,
    );
  }
}
