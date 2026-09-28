import 'package:flutter/foundation.dart';

@immutable
class LeagueAccuracyStat {
  final String leagueName;
  final int total;
  final int won;
  final int lost;
  final double winRate;

  const LeagueAccuracyStat({
    required this.leagueName,
    required this.total,
    required this.won,
    required this.lost,
    required this.winRate,
  });

  factory LeagueAccuracyStat.fromJson(Map<String, dynamic> json) {
    return LeagueAccuracyStat(
      leagueName: json['leagueName']?.toString() ?? 'Other',
      total: (json['total'] is num) ? (json['total'] as num).toInt() : 0,
      won: (json['won'] is num) ? (json['won'] as num).toInt() : 0,
      lost: (json['lost'] is num) ? (json['lost'] as num).toInt() : 0,
      winRate: (json['winRate'] is num) ? (json['winRate'] as num).toDouble() : 0.0,
    );
  }
}

@immutable
class AiPerformanceSummary {
  final bool hasData;
  final bool minSampleReached;
  final int totalSettled;
  final int totalWon;
  final int totalLost;
  final double accuracyRate;
  final double winRate;
  final int forecastStreak;
  final int currentStreak;
  final String? streakLeague;
  final int activeForecastsCount;
  final int activeLeaguesCount;
  final int activeMatchesCount;
  final List<String> activeLeagues;
  final List<LeagueAccuracyStat> leagueBreakdown;
  final DateTime? lastAuditedAt;

  const AiPerformanceSummary({
    required this.hasData,
    required this.minSampleReached,
    required this.totalSettled,
    required this.totalWon,
    required this.totalLost,
    required this.accuracyRate,
    required this.winRate,
    required this.forecastStreak,
    required this.currentStreak,
    this.streakLeague,
    required this.activeForecastsCount,
    required this.activeLeaguesCount,
    required this.activeMatchesCount,
    required this.activeLeagues,
    required this.leagueBreakdown,
    this.lastAuditedAt,
  });

  factory AiPerformanceSummary.fromJson(Map<String, dynamic> json) {
    final rawLeagues = (json['leagueBreakdown'] as List<dynamic>?) ?? [];
    final rawActive = (json['activeLeagues'] as List<dynamic>?) ?? [];

    final wRate = (json['accuracyRate'] is num)
        ? (json['accuracyRate'] as num).toDouble()
        : ((json['winRate'] is num) ? (json['winRate'] as num).toDouble() : 0.0);

    final fStreak = (json['forecastStreak'] is num)
        ? (json['forecastStreak'] as num).toInt()
        : ((json['currentStreak'] is num) ? (json['currentStreak'] as num).toInt() : 0);

    return AiPerformanceSummary(
      hasData: json['hasData'] == true,
      minSampleReached: json['minSampleReached'] == true,
      totalSettled: (json['totalSettled'] is num) ? (json['totalSettled'] as num).toInt() : 0,
      totalWon: (json['totalWon'] is num) ? (json['totalWon'] as num).toInt() : 0,
      totalLost: (json['totalLost'] is num) ? (json['totalLost'] as num).toInt() : 0,
      accuracyRate: wRate,
      winRate: wRate,
      forecastStreak: fStreak,
      currentStreak: fStreak,
      streakLeague: json['streakLeague']?.toString(),
      activeForecastsCount: (json['activeForecastsCount'] is num) ? (json['activeForecastsCount'] as num).toInt() : 0,
      activeLeaguesCount: (json['activeLeaguesCount'] is num) ? (json['activeLeaguesCount'] as num).toInt() : 0,
      activeMatchesCount: (json['activeMatchesCount'] is num) ? (json['activeMatchesCount'] as num).toInt() : 0,
      activeLeagues: rawActive.map((e) => e.toString()).toList(),
      leagueBreakdown: rawLeagues.map((e) => LeagueAccuracyStat.fromJson(e as Map<String, dynamic>)).toList(),
      lastAuditedAt: json['lastAuditedAt'] != null
          ? DateTime.tryParse(json['lastAuditedAt'].toString())
          : null,
    );
  }
}

@immutable
class AiMatchForecast {
  final String id;
  final int fixtureId;
  final String matchName;
  final int? leagueId;
  final String? leagueName;
  final String homeTeam;
  final String awayTeam;
  final String? homeLogo;
  final String? awayLogo;
  final String? leagueLogo;
  final String forecast;
  final String market;
  final double winProbability;
  final String confidenceTier;
  final int confidenceScore;
  final List<String> tacticalReasons;
  final DateTime kickoffAt;
  final String status;

  const AiMatchForecast({
    required this.id,
    required this.fixtureId,
    required this.matchName,
    this.leagueId,
    this.leagueName,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    this.leagueLogo,
    required this.forecast,
    required this.market,
    required this.winProbability,
    required this.confidenceTier,
    required this.confidenceScore,
    required this.tacticalReasons,
    required this.kickoffAt,
    required this.status,
  });

  factory AiMatchForecast.fromJson(Map<String, dynamic> json) {
    final rawReasons = (json['tacticalReasons'] as List<dynamic>?) ?? [];
    return AiMatchForecast(
      id: json['id']?.toString() ?? '',
      fixtureId: (json['fixtureId'] is num) ? (json['fixtureId'] as num).toInt() : 0,
      matchName: json['matchName']?.toString() ?? '',
      leagueId: (json['leagueId'] is num) ? (json['leagueId'] as num).toInt() : null,
      leagueName: json['leagueName']?.toString(),
      homeTeam: json['homeTeam']?.toString() ?? '',
      awayTeam: json['awayTeam']?.toString() ?? '',
      homeLogo: json['homeLogo']?.toString(),
      awayLogo: json['awayLogo']?.toString(),
      leagueLogo: json['leagueLogo']?.toString(),
      forecast: json['forecast']?.toString() ?? (json['pick']?.toString() ?? 'Match Analysis Pending'),
      market: json['market']?.toString() ?? '1X2',
      winProbability: (json['winProbability'] is num)
          ? (json['winProbability'] as num).toDouble()
          : ((json['trueProbability'] is num) ? (json['trueProbability'] as num).toDouble() : 50.0),
      confidenceTier: json['confidenceTier']?.toString() ?? 'HIGH_CONVICTION',
      confidenceScore: (json['confidenceScore'] is num) ? (json['confidenceScore'] as num).toInt() : 75,
      tacticalReasons: rawReasons.map((e) => e.toString()).toList(),
      kickoffAt: json['kickoffAt'] != null
          ? DateTime.tryParse(json['kickoffAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      status: json['status']?.toString() ?? 'PENDING',
    );
  }
}

@immutable
class AiVerifiedPick {
  final String id;
  final int fixtureId;
  final String matchName;
  final int? leagueId;
  final String? leagueName;
  final String homeTeam;
  final String awayTeam;
  final String? homeLogo;
  final String? awayLogo;
  final String? leagueLogo;
  final String pick;
  final String market;
  final double? trueProbability;
  final String confidenceTier;
  final int? confidenceScore;
  final List<String> tacticalReasons;
  final String status; // 'WON', 'LOST', 'VOID', 'PENDING'
  final int? homeScore;
  final int? awayScore;
  final String? scoreline;
  final DateTime kickoffAt;
  final DateTime? settledAt;

  const AiVerifiedPick({
    required this.id,
    required this.fixtureId,
    required this.matchName,
    this.leagueId,
    this.leagueName,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    this.leagueLogo,
    required this.pick,
    required this.market,
    this.trueProbability,
    required this.confidenceTier,
    this.confidenceScore,
    required this.tacticalReasons,
    required this.status,
    this.homeScore,
    this.awayScore,
    this.scoreline,
    required this.kickoffAt,
    this.settledAt,
  });

  factory AiVerifiedPick.fromJson(Map<String, dynamic> json) {
    final rawReasons = (json['tacticalReasons'] as List<dynamic>?) ?? [];
    return AiVerifiedPick(
      id: json['id']?.toString() ?? '',
      fixtureId: (json['fixtureId'] is num) ? (json['fixtureId'] as num).toInt() : 0,
      matchName: json['matchName']?.toString() ?? '',
      leagueId: (json['leagueId'] is num) ? (json['leagueId'] as num).toInt() : null,
      leagueName: json['leagueName']?.toString(),
      homeTeam: json['homeTeam']?.toString() ?? '',
      awayTeam: json['awayTeam']?.toString() ?? '',
      homeLogo: json['homeLogo']?.toString(),
      awayLogo: json['awayLogo']?.toString(),
      leagueLogo: json['leagueLogo']?.toString(),
      pick: json['pick']?.toString() ?? '',
      market: json['market']?.toString() ?? '1X2',
      trueProbability: (json['trueProbability'] is num) ? (json['trueProbability'] as num).toDouble() : null,
      confidenceTier: json['confidenceTier']?.toString() ?? 'HIGH_CONVICTION',
      confidenceScore: (json['confidenceScore'] is num) ? (json['confidenceScore'] as num).toInt() : null,
      tacticalReasons: rawReasons.map((e) => e.toString()).toList(),
      status: json['status']?.toString() ?? 'PENDING',
      homeScore: (json['homeScore'] is num) ? (json['homeScore'] as num).toInt() : null,
      awayScore: (json['awayScore'] is num) ? (json['awayScore'] as num).toInt() : null,
      scoreline: json['scoreline']?.toString(),
      kickoffAt: json['kickoffAt'] != null
          ? DateTime.tryParse(json['kickoffAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      settledAt: json['settledAt'] != null
          ? DateTime.tryParse(json['settledAt'].toString())
          : null,
    );
  }
}
