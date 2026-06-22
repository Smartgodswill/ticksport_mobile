import 'package:equatable/equatable.dart';

enum MatchStatus { upcoming, live, finished }

class MatchEntity extends Equatable {
  final String id;
  final String sport;
  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;
  final DateTime matchTime;
  final MatchStatus status;
  final double? spread;
  final double? overUnder;
  final double? homeOdds;
  final double? awayOdds;

  const MatchEntity({
    required this.id,
    required this.sport,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    required this.matchTime,
    required this.status,
    this.spread,
    this.overUnder,
    this.homeOdds,
    this.awayOdds,
  });

  @override
  List<Object?> get props => [id, sport, homeTeam, awayTeam, homeScore, awayScore, matchTime, status];
}
