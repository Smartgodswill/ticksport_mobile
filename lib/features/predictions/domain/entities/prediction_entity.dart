import 'package:equatable/equatable.dart';

class PredictionEntity extends Equatable {
  final String id;
  final String matchId;
  final String homeTeam;
  final String awayTeam;
  final double homeWinProbability;
  final double awayWinProbability;
  final String recommendedBet;
  final String rationale;
  final double confidenceScore;
  final List<String> keyFactors;

  const PredictionEntity({
    required this.id,
    required this.matchId,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeWinProbability,
    required this.awayWinProbability,
    required this.recommendedBet,
    required this.rationale,
    required this.confidenceScore,
    required this.keyFactors,
  });

  @override
  List<Object> get props => [id, matchId];
}
