import '../../domain/entities/match_entity.dart';

/// Parses match JSON from the backend.
///
/// The backend normalises both Apify (SofaScore) and API-Football into one
/// canonical shape (`home_team`, `away_team`, `league`, `goals`, `status`, …).
/// This parser also accepts legacy/raw provider shapes as a safety net so you
/// can switch `DATA_PROVIDER` in `.env` without changing the Flutter app.
abstract final class MatchModel {
  static MatchEntity fromJson(Map<String, dynamic> json) {
    final fixtureMap = json['fixture'] is Map
        ? json['fixture'] as Map<String, dynamic>
        : null;
    final teamsMap = json['teams'] is Map
        ? json['teams'] as Map<String, dynamic>
        : null;
    final leagueMap = json['league'] is Map
        ? json['league'] as Map<String, dynamic>
        : null;
    final goalsMap = json['goals'] is Map
        ? json['goals'] as Map<String, dynamic>
        : null;

    final id =
        (fixtureMap != null ? fixtureMap['id'] : json['id'])?.toString() ?? '';

    String parseTeamName(dynamic field) {
      if (field == null) return '';
      if (field is Map) return (field['name'] ?? '') as String;
      return field.toString();
    }

    String? parseTeamLogo(dynamic field, String? fallback) {
      if (field == null) return fallback;
      if (field is Map) return field['logo'] as String?;
      return field.toString();
    }

    // Determine home team
    final homeField = teamsMap != null
        ? teamsMap['home']
        : (json['home_team'] ?? json['homeTeam'] ?? json['homeTeamName']);
    final homeTeamName = parseTeamName(homeField);
    final homeTeamLogo = parseTeamLogo(
      homeField,
      json['home_team_logo'] as String?,
    );

    // Determine away team
    final awayField = teamsMap != null
        ? teamsMap['away']
        : (json['away_team'] ?? json['awayTeam'] ?? json['awayTeamName']);
    final awayTeamName = parseTeamName(awayField);
    final awayTeamLogo = parseTeamLogo(
      awayField,
      json['away_team_logo'] as String?,
    );

    // Determine league name/logo/country
    String leagueName = '';
    String? leagueLogo;
    String? leagueCountry;
    if (leagueMap != null) {
      leagueName = (leagueMap['name'] ?? '').toString();
      leagueLogo = leagueMap['logo'] as String?;
      leagueCountry = leagueMap['country'] as String?;
    } else {
      final rawLeague =
          json['league'] ??
          json['tournament'] ??
          json['league_name'] ??
          json['league_id']?.toString() ??
          '';
      if (rawLeague is Map) {
        leagueName = (rawLeague['name'] ?? '').toString();
        leagueLogo = rawLeague['logo'] as String?;
        leagueCountry = rawLeague['country'] as String?;
      } else {
        leagueName = rawLeague.toString();
        leagueLogo = json['league_flag'] as String?;
        leagueCountry = json['league_country'] ?? json['country'] as String?;
      }
    }

    // Determine status & elapsed
    MatchStatus status = MatchStatus.upcoming;
    String? elapsedStr;
    final statusField = fixtureMap != null
        ? fixtureMap['status']
        : json['status'];
    if (statusField is Map) {
      final short = (statusField['short'] ?? '').toString().toUpperCase();
      if (short == 'NS' || short == 'TBD') {
        status = MatchStatus.upcoming;
      } else if (short == 'FT' ||
          short == 'AET' ||
          short == 'PEN' ||
          short == 'SUSP' ||
          short == 'INT' ||
          short == 'PST' ||
          short == 'CANC' ||
          short == 'ABD') {
        status = MatchStatus.finished;
      } else {
        status = MatchStatus.live;
      }
      elapsedStr = statusField['elapsed']?.toString();
    } else if (statusField is String) {
      status = _parseStatus(statusField);
    } else if (json['statusType'] is String) {
      status = _parseStatus(json['statusType'] as String);
    }

    // Determine goals/scores
    int? homeScore;
    int? awayScore;
    if (goalsMap != null) {
      homeScore = _asInt(goalsMap['home']);
      awayScore = _asInt(goalsMap['away']);
    } else if (json['goals'] is Map) {
      final rawGoals = json['goals'] as Map;
      homeScore = _asInt(rawGoals['home']);
      awayScore = _asInt(rawGoals['away']);
    } else {
      homeScore = _asInt(json['home_score'] ?? json['homeScore']);
      awayScore = _asInt(json['away_score'] ?? json['awayScore']);
    }

    // Determine kickoff time
    final rawDate =
        (fixtureMap != null
            ? (fixtureMap['date'] ?? fixtureMap['start_at'])
            : null) ??
        json['start_at'] ??
        json['event_date'] ??
        DateTime.now().toIso8601String();
    final kickoffTime = DateTime.parse(rawDate as String);

    return MatchEntity(
      id: id,
      leagueName: leagueName,
      leagueLogo: leagueLogo,
      leagueCountry: leagueCountry,
      homeTeamName: homeTeamName,
      homeTeamLogo: homeTeamLogo,
      awayTeamName: awayTeamName,
      awayTeamLogo: awayTeamLogo,
      homeScore: homeScore,
      awayScore: awayScore,
      minute: elapsedStr ?? json['current_minute']?.toString(),
      kickoffTime: kickoffTime,
      status: status,
      tvChannel: json['tv_channel'] as String?,
      odds: json['odds'] is Map ? Map<String, dynamic>.from(json['odds'] as Map) : null,
      broadcast: json['broadcast'] is Map
          ? Map<String, dynamic>.from(json['broadcast'] as Map)
          : (json['broadcast'] is List
              ? {for (int i = 0; i < (json['broadcast'] as List).length; i++) 'ch_$i': (json['broadcast'] as List)[i].toString()}
              : null),
      stats: json['stats'] is Map
          ? Map<String, dynamic>.from(json['stats'] as Map)
          : (json['stats'] is List ? {'response': json['stats']} : null),
      lineups: json['lineups'] as List<dynamic>?,
      events: json['events'] as List<dynamic>?,
      aiPrediction: (json['ai_prediction'] ?? json['aiPrediction']) as Map<String, dynamic>?,
    );
  }

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static MatchStatus _parseStatus(String? status) => switch (status?.toLowerCase()) {
    'live' ||
    'inprogress' ||
    '1h' ||
    '2h' ||
    'ht' ||
    'et' => MatchStatus.live,
    'finished' ||
    'ft' ||
    'ended' ||
    'aet' ||
    'pen' => MatchStatus.finished,
    _ => MatchStatus.upcoming,
  };
}
