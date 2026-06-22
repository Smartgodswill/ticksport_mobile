class WcTeam {
  final String name;
  final String flag;
  final String logo;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;
  final int points;
  final String form;

  const WcTeam({
    required this.name,
    required this.flag,
    this.logo = '',
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.points,
    this.form = '',
  });

  int get goalDiff => goalsFor - goalsAgainst;

  factory WcTeam.fromJson(Map<String, dynamic> j) => WcTeam(
        name: j['name'] as String,
        flag: (j['flag'] ?? '') as String,
        logo: (j['logo'] ?? '') as String,
        played: (j['played'] ?? j['mp'] ?? 0) as int,
        won: (j['won'] ?? j['w'] ?? 0) as int,
        drawn: (j['drawn'] ?? j['d'] ?? 0) as int,
        lost: (j['lost'] ?? j['l'] ?? 0) as int,
        goalsFor: (j['goalsFor'] ?? j['gf'] ?? 0) as int,
        goalsAgainst: (j['goalsAgainst'] ?? j['ga'] ?? 0) as int,
        points: (j['points'] ?? j['pts'] ?? 0) as int,
        form: (j['form'] ?? '') as String,
      );
}

class WcGroup {
  final String letter;
  final List<WcTeam> teams;

  const WcGroup({required this.letter, required this.teams});

  String get name =>
      letter.startsWith('Group') ? letter : 'Group $letter';

  factory WcGroup.fromJson(Map<String, dynamic> j) => WcGroup(
        letter: (j['letter'] ?? j['name'] ?? 'A') as String,
        teams: ((j['teams'] ?? j['standings'] ?? []) as List<dynamic>)
            .map((t) => WcTeam.fromJson(t as Map<String, dynamic>))
            .toList(),
      );
}

class WcStandingsResult {
  final int season;
  final bool isActive;
  final List<WcGroup> groups;

  const WcStandingsResult({
    required this.season,
    required this.isActive,
    required this.groups,
  });

  factory WcStandingsResult.fromJson(Map<String, dynamic> j) =>
      WcStandingsResult(
        season: (j['season'] as int?) ?? 2026,
        isActive: (j['isActive'] as bool?) ?? true,
        groups: ((j['groups'] ?? []) as List<dynamic>)
            .map((g) => WcGroup.fromJson(g as Map<String, dynamic>))
            .toList(),
      );
}

// ── Fallback data shown when backend endpoint isn't ready ────────────────────
// Based on the 2026 FIFA World Cup group stage draw (Dec 2024).
// Replace with live API response when /world-cup/groups is implemented.
final kFallbackWcGroups = <WcGroup>[
  WcGroup(letter: 'A', teams: [
    WcTeam(name: 'USA', flag: '🇺🇸', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Panama', flag: '🇵🇦', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Bolivia', flag: '🇧🇴', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Serbia', flag: '🇷🇸', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'B', teams: [
    WcTeam(name: 'Mexico', flag: '🇲🇽', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'New Zealand', flag: '🇳🇿', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Saudi Arabia', flag: '🇸🇦', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Portugal', flag: '🇵🇹', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'C', teams: [
    WcTeam(name: 'Canada', flag: '🇨🇦', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Uruguay', flag: '🇺🇾', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Chile', flag: '🇨🇱', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Nigeria', flag: '🇳🇬', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'D', teams: [
    WcTeam(name: 'Brazil', flag: '🇧🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Japan', flag: '🇯🇵', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Croatia', flag: '🇭🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Cameroon', flag: '🇨🇲', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'E', teams: [
    WcTeam(name: 'Germany', flag: '🇩🇪', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Colombia', flag: '🇨🇴', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Senegal', flag: '🇸🇳', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Costa Rica', flag: '🇨🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'F', teams: [
    WcTeam(name: 'France', flag: '🇫🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Argentina', flag: '🇦🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Ecuador', flag: '🇪🇨', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Ivory Coast', flag: '🇨🇮', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'G', teams: [
    WcTeam(name: 'England', flag: '🏴󠁧󠁢󠁥󠁮󠁧󠁿', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Spain', flag: '🇪🇸', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Morocco', flag: '🇲🇦', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Iran', flag: '🇮🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'H', teams: [
    WcTeam(name: 'Netherlands', flag: '🇳🇱', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Belgium', flag: '🇧🇪', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Poland', flag: '🇵🇱', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Ghana', flag: '🇬🇭', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'I', teams: [
    WcTeam(name: 'Portugal', flag: '🇵🇹', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Mexico', flag: '🇲🇽', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Australia', flag: '🇦🇺', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Algeria', flag: '🇩🇿', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'J', teams: [
    WcTeam(name: 'Italy', flag: '🇮🇹', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'South Korea', flag: '🇰🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Turkey', flag: '🇹🇷', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Zambia', flag: '🇿🇲', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'K', teams: [
    WcTeam(name: 'Switzerland', flag: '🇨🇭', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Denmark', flag: '🇩🇰', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Venezuela', flag: '🇻🇪', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Kenya', flag: '🇰🇪', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
  WcGroup(letter: 'L', teams: [
    WcTeam(name: 'Ukraine', flag: '🇺🇦', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Peru', flag: '🇵🇪', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Cuba', flag: '🇨🇺', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
    WcTeam(name: 'Tanzania', flag: '🇹🇿', played: 0, won: 0, drawn: 0, lost: 0, goalsFor: 0, goalsAgainst: 0, points: 0),
  ]),
];
