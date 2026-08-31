class LeaderboardEntryModel {
  final int rank;
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final int score;
  final String? badge;
  final String? prizePreview;
  final int distanceToNext;
  final bool isVip;
  final bool isAnnual;

  LeaderboardEntryModel({
    required this.rank,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.score,
    this.badge,
    this.prizePreview,
    this.distanceToNext = 0,
    this.isVip = false,
    this.isAnnual = false,
  });

  factory LeaderboardEntryModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntryModel(
      rank: json["rank"] ?? 1,
      userId: json["userId"] ?? "",
      displayName: json["displayName"] ?? "Player",
      avatarUrl: json["avatarUrl"],
      score: json["score"] ?? 0,
      badge: json["badge"],
      prizePreview: json["prizePreview"],
      distanceToNext: json["distanceToNext"] ?? 0,
      isVip: json["isVip"] ?? false,
      isAnnual: json["isAnnual"] ?? false,
    );
  }
}

class WeeklyLeaderboardResponse {
  final String category;
  final String weekStart;
  final String weekEnd;
  final int msRemaining;
  final String timeRemainingFormatted;
  final List<LeaderboardEntryModel> topThree;
  final List<LeaderboardEntryModel> standings;
  final LeaderboardEntryModel? userStanding;

  WeeklyLeaderboardResponse({
    required this.category,
    required this.weekStart,
    required this.weekEnd,
    required this.msRemaining,
    required this.timeRemainingFormatted,
    required this.topThree,
    required this.standings,
    this.userStanding,
  });

  factory WeeklyLeaderboardResponse.fromJson(Map<String, dynamic> json) {
    final topThreeList = (json["topThree"] as List<dynamic>?) ?? [];
    final standingsList = (json["standings"] as List<dynamic>?) ?? [];

    return WeeklyLeaderboardResponse(
      category: json["category"] ?? "predictions",
      weekStart: json["weekStart"] ?? "",
      weekEnd: json["weekEnd"] ?? "",
      msRemaining: json["msRemaining"] ?? 0,
      timeRemainingFormatted: json["timeRemainingFormatted"] ?? "",
      topThree: topThreeList.map((e) => LeaderboardEntryModel.fromJson(e as Map<String, dynamic>)).toList(),
      standings: standingsList.map((e) => LeaderboardEntryModel.fromJson(e as Map<String, dynamic>)).toList(),
      userStanding: json["userStanding"] != null
          ? LeaderboardEntryModel.fromJson(json["userStanding"] as Map<String, dynamic>)
          : null,
    );
  }
}
