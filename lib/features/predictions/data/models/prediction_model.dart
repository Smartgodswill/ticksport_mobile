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

  PredictionModel({
    required this.id,
    required this.userId,
    required this.match,
    required this.prediction,
    required this.coinsStaked,
    required this.createdAt,
    this.status = 'PENDING',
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
  });

  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    final metadata = json['metadata'] as Map<String, dynamic>?;
    double? parsedOdds = (json['odds'] as num?)?.toDouble() ?? (metadata?['odds'] as num?)?.toDouble();
    int? parsedFixtureId = json['fixtureId'] as int? ?? metadata?['fixtureId'] as int?;

    String? homeName;
    String? homeLogo;
    if (json['homeTeam'] != null) {
      final ht = json['homeTeam'] as Map<String, dynamic>;
      homeName = ht['name'] as String?;
      homeLogo = ht['logo'] as String?;
    }

    String? awayName;
    String? awayLogo;
    if (json['awayTeam'] != null) {
      final at = json['awayTeam'] as Map<String, dynamic>;
      awayName = at['name'] as String?;
      awayLogo = at['logo'] as String?;
    }

    final matchDateStr = json['matchDate'] as String?;
    final parsedMatchDate = matchDateStr != null ? DateTime.parse(matchDateStr) : null;

    return PredictionModel(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? json['user_id'] as String? ?? '',
      match: json['match'] as String? ?? '',
      prediction: json['prediction'] as String? ?? '',
      coinsStaked: json['coinsStaked'] as int? ?? json['coins_staked'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String? ?? json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      status: json['status'] as String? ?? 'PENDING',
      coinsWon: json['coinsWon'] as int? ?? json['coins_won'] as int?,
      odds: parsedOdds,
      fixtureId: parsedFixtureId,
      homeTeamName: homeName,
      awayTeamName: awayName,
      homeTeamLogo: homeLogo,
      awayTeamLogo: awayLogo,
      potentialReturn: json['potentialReturn'] as int?,
      matchDate: parsedMatchDate,
      matchStatus: json['matchStatus'] as String?,
      homeScore: json['homeScore'] as int?,
      awayScore: json['awayScore'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'match': match,
        'prediction': prediction,
        'coinsStaked': coinsStaked,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'coinsWon': coinsWon,
        'odds': odds,
        'fixtureId': fixtureId,
        'homeTeamName': homeTeamName,
        'awayTeamName': awayTeamName,
        'homeTeamLogo': homeTeamLogo,
        'awayTeamLogo': awayTeamLogo,
        'potentialReturn': potentialReturn,
        'matchDate': matchDate?.toIso8601String(),
        'matchStatus': matchStatus,
        'homeScore': homeScore,
        'awayScore': awayScore,
      };
}
