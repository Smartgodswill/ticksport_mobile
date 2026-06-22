class AiPredictionTeamResult {
  final String name;
  final int winProbability;
  final String recentForm;

  const AiPredictionTeamResult({
    required this.name,
    required this.winProbability,
    required this.recentForm,
  });

  factory AiPredictionTeamResult.fromJson(Map<String, dynamic> json) {
    return AiPredictionTeamResult(
      name: json['name'] as String? ?? '',
      winProbability: json['winProbability'] as int? ?? 0,
      recentForm: json['recentForm'] as String? ?? '',
    );
  }
}

class AiPredictionResultData {
  final AiPredictionTeamResult homeTeam;
  final AiPredictionTeamResult awayTeam;
  final int drawProbability;
  final String prediction;
  final String confidence;
  final String analysis;
  final List<String> keyFactors;
  final String headToHeadSummary;

  const AiPredictionResultData({
    required this.homeTeam,
    required this.awayTeam,
    required this.drawProbability,
    required this.prediction,
    required this.confidence,
    required this.analysis,
    required this.keyFactors,
    required this.headToHeadSummary,
  });

  factory AiPredictionResultData.fromJson(Map<String, dynamic> json) {
    return AiPredictionResultData(
      homeTeam: AiPredictionTeamResult.fromJson(
          json['homeTeam'] as Map<String, dynamic>? ?? {}),
      awayTeam: AiPredictionTeamResult.fromJson(
          json['awayTeam'] as Map<String, dynamic>? ?? {}),
      drawProbability: json['drawProbability'] as int? ?? 0,
      prediction: json['prediction'] as String? ?? '',
      confidence: json['confidence'] as String? ?? '',
      analysis: json['analysis'] as String? ?? '',
      keyFactors:
          (json['keyFactors'] as List<dynamic>?)?.cast<String>() ?? [],
      headToHeadSummary: json['headToHeadSummary'] as String? ?? '',
    );
  }
}

class AiPredictionModel {
  final String id;
  final String userId;
  final String match;
  final String prediction;
  final int coinsStaked;
  final DateTime createdAt;

  AiPredictionModel({
    required this.id,
    required this.userId,
    required this.match,
    required this.prediction,
    required this.coinsStaked,
    required this.createdAt,
  });

  factory AiPredictionModel.fromJson(Map<String, dynamic> json) {
    return AiPredictionModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      match: json['match'] as String? ?? '',
      prediction: json['prediction'] as String? ?? '',
      coinsStaked:
          json['coinsStaked'] as int? ?? json['coinsUsed'] as int? ?? 60,
      createdAt: DateTime.tryParse(
              json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'match': match,
        'prediction': prediction,
        'coinsStaked': coinsStaked,
        'createdAt': createdAt.toIso8601String(),
      };
}

class GenerateAiPredictionResult {
  final AiPredictionModel prediction;
  final int coinsUsed;
  final int remainingBalance;
  final AiPredictionResultData result;

  GenerateAiPredictionResult({
    required this.prediction,
    required this.coinsUsed,
    required this.remainingBalance,
    required this.result,
  });

  factory GenerateAiPredictionResult.fromJson(Map<String, dynamic> json) {
    final predJson =
        json['prediction'] as Map<String, dynamic>? ?? {};
    return GenerateAiPredictionResult(
      prediction: AiPredictionModel.fromJson(predJson),
      coinsUsed: predJson['coinsUsed'] as int? ??
          json['coinsUsed'] as int? ?? 0,
      remainingBalance: predJson['remainingBalance'] as int? ??
          json['remainingBalance'] as int? ?? 0,
      result: AiPredictionResultData.fromJson(
          json['result'] as Map<String, dynamic>? ?? {}),
    );
  }
}
