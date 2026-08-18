import 'package:equatable/equatable.dart';

enum MatchStatus { upcoming, live, finished }

class MatchEntity extends Equatable {
  final String id;
  final String leagueName;
  final String? leagueLogo;
  final String? leagueCountry;
  final String homeTeamName;
  final String? homeTeamLogo;
  final String awayTeamName;
  final String? awayTeamLogo;
  final int? homeScore;
  final int? awayScore;
  final String? minute;
  final DateTime kickoffTime;
  final MatchStatus status;
  final String? tvChannel;
  final Map<String, dynamic>? odds;
  final Map<String, dynamic>? broadcast;
  final Map<String, dynamic>? stats;
  final List<dynamic>? lineups;
  final List<dynamic>? events;
  final Map<String, dynamic>? aiPrediction;

  const MatchEntity({
    required this.id,
    required this.leagueName,
    this.leagueLogo,
    this.leagueCountry,
    required this.homeTeamName,
    this.homeTeamLogo,
    required this.awayTeamName,
    this.awayTeamLogo,
    this.homeScore,
    this.awayScore,
    this.minute,
    required this.kickoffTime,
    required this.status,
    this.tvChannel,
    this.odds,
    this.broadcast,
    this.stats,
    this.lineups,
    this.events,
    this.aiPrediction,
  });

  MatchEntity copyWith({
    String? id,
    String? leagueName,
    String? leagueLogo,
    String? leagueCountry,
    String? homeTeamName,
    String? homeTeamLogo,
    String? awayTeamName,
    String? awayTeamLogo,
    int? homeScore,
    int? awayScore,
    String? minute,
    DateTime? kickoffTime,
    MatchStatus? status,
    String? tvChannel,
    Map<String, dynamic>? odds,
    Map<String, dynamic>? broadcast,
    Map<String, dynamic>? stats,
    List<dynamic>? lineups,
    List<dynamic>? events,
  }) {
    return MatchEntity(
      id: id ?? this.id,
      leagueName: leagueName ?? this.leagueName,
      leagueLogo: leagueLogo ?? this.leagueLogo,
      leagueCountry: leagueCountry ?? this.leagueCountry,
      homeTeamName: homeTeamName ?? this.homeTeamName,
      homeTeamLogo: homeTeamLogo ?? this.homeTeamLogo,
      awayTeamName: awayTeamName ?? this.awayTeamName,
      awayTeamLogo: awayTeamLogo ?? this.awayTeamLogo,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      minute: minute ?? this.minute,
      kickoffTime: kickoffTime ?? this.kickoffTime,
      status: status ?? this.status,
      tvChannel: tvChannel ?? this.tvChannel,
      odds: odds ?? this.odds,
      broadcast: broadcast ?? this.broadcast,
      stats: stats ?? this.stats,
      lineups: lineups ?? this.lineups,
      events: events ?? this.events,
    );
  }

  @override
  List<Object?> get props => [id];
}
