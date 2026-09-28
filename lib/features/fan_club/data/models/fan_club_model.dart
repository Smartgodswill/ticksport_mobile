class FanClubLeague {
  final int leagueId;
  final String name;
  final String country;
  final String? slug;
  final String? color;
  final String? imageUrl;
  final String? currentSeason;
  final int activeCyclesCount;
  final int clubsCount;
  final bool isActive;
  final bool hasActiveBallot;

  const FanClubLeague({
    required this.leagueId,
    required this.name,
    required this.country,
    this.slug,
    this.color,
    this.imageUrl,
    this.currentSeason,
    required this.activeCyclesCount,
    required this.clubsCount,
    this.isActive = true,
    this.hasActiveBallot = false,
  });

  factory FanClubLeague.fromJson(Map<String, dynamic> json) {
    final activeCount = json['activeCyclesCount'] ?? 0;
    return FanClubLeague(
      leagueId: json['leagueId'] ?? 0,
      name: json['name'] ?? '',
      country: json['country'] ?? '',
      slug: json['slug'],
      color: json['color'],
      imageUrl: json['imageUrl'] ?? json['logoUrl'],
      currentSeason: json['currentSeason'],
      activeCyclesCount: activeCount,
      clubsCount: json['clubsCount'] ?? 20,
      isActive: json['isActive'] ?? true,
      hasActiveBallot: json['hasActiveBallot'] ?? (activeCount > 0),
    );
  }
}

class ActiveCycleSummary {
  final String id;
  final String type;
  final String title;
  final int? cycleNumber;
  final DateTime? endAt;
  final int nomineesCount;
  final int totalVotesCast;

  const ActiveCycleSummary({
    required this.id,
    required this.type,
    required this.title,
    this.cycleNumber,
    this.endAt,
    this.nomineesCount = 0,
    this.totalVotesCast = 0,
  });

  factory ActiveCycleSummary.fromJson(Map<String, dynamic> json) {
    return ActiveCycleSummary(
      id: json['id'] ?? '',
      type: json['type'] ?? 'WEEK',
      title: json['title'] ?? '',
      cycleNumber: json['cycleNumber'],
      endAt: json['endAt'] != null ? DateTime.tryParse(json['endAt']) : null,
      nomineesCount: json['nomineesCount'] ?? 0,
      totalVotesCast: json['totalVotesCast'] ?? 0,
    );
  }
}

class FanClubTeam {
  final String id;
  final int clubId;
  final int leagueId;
  final String name;
  final String? shortName;
  final String? logoUrl;
  final bool hasActiveCycle;
  final ActiveCycleSummary? activeCycle;

  const FanClubTeam({
    required this.id,
    required this.clubId,
    required this.leagueId,
    required this.name,
    this.shortName,
    this.logoUrl,
    required this.hasActiveCycle,
    this.activeCycle,
  });

  factory FanClubTeam.fromJson(Map<String, dynamic> json) {
    return FanClubTeam(
      id: json['id'] ?? '',
      clubId: json['clubId'] ?? 0,
      leagueId: json['leagueId'] ?? 0,
      name: json['name'] ?? '',
      shortName: json['shortName'],
      logoUrl: json['logoUrl'],
      hasActiveCycle: json['hasActiveCycle'] ?? false,
      activeCycle: json['activeCycle'] != null ? ActiveCycleSummary.fromJson(json['activeCycle']) : null,
    );
  }
}

class NomineeCoreStats {
  final int goals;
  final int assists;
  final double rating;
  final int minutes;
  final int matchesPlayed;
  final List<double> form;

  const NomineeCoreStats({
    required this.goals,
    required this.assists,
    required this.rating,
    required this.minutes,
    required this.matchesPlayed,
    required this.form,
  });

  factory NomineeCoreStats.fromJson(Map<String, dynamic> json) {
    final formRaw = json['form'] as List<dynamic>?;
    final formList = formRaw?.map((e) => (e as num).toDouble()).toList() ?? [7.0, 7.5, 8.0, 7.8, 8.5];
    return NomineeCoreStats(
      goals: json['goals'] ?? 0,
      assists: json['assists'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 7.0,
      minutes: json['minutes'] ?? 90,
      matchesPlayed: json['matchesPlayed'] ?? 1,
      form: formList,
    );
  }
}

class NomineeAdvancedStats {
  final int duelsWon;
  final int keyPasses;
  final String passAccuracy;
  final bool cleanSheet;
  final int recoveries;
  final String sprintSpeed;

  const NomineeAdvancedStats({
    required this.duelsWon,
    required this.keyPasses,
    required this.passAccuracy,
    required this.cleanSheet,
    required this.recoveries,
    required this.sprintSpeed,
  });

  factory NomineeAdvancedStats.fromJson(Map<String, dynamic> json) {
    return NomineeAdvancedStats(
      duelsWon: json['duelsWon'] ?? 0,
      keyPasses: json['keyPasses'] ?? 0,
      passAccuracy: json['passAccuracy'] ?? '85%',
      cleanSheet: json['cleanSheet'] ?? false,
      recoveries: json['recoveries'] ?? 0,
      sprintSpeed: json['sprintSpeed'] ?? '32.0 km/h',
    );
  }
}

class LiveExitPollData {
  final int voteCount;
  final double percentage;

  const LiveExitPollData({
    required this.voteCount,
    required this.percentage,
  });

  factory LiveExitPollData.fromJson(Map<String, dynamic> json) {
    return LiveExitPollData(
      voteCount: json['voteCount'] ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class CycleNomineeModel {
  final String id;
  final int playerId;
  final String playerName;
  final String? playerPhoto;
  final String position;
  final NomineeCoreStats coreStats;
  final NomineeAdvancedStats? advancedStats;
  final String? aiDossier;
  final bool aiDossierLocked;
  final LiveExitPollData? liveExitPoll;
  final bool isUserPick;

  const CycleNomineeModel({
    required this.id,
    required this.playerId,
    required this.playerName,
    this.playerPhoto,
    required this.position,
    required this.coreStats,
    this.advancedStats,
    this.aiDossier,
    this.aiDossierLocked = true,
    this.liveExitPoll,
    this.isUserPick = false,
  });

  factory CycleNomineeModel.fromJson(Map<String, dynamic> json) {
    return CycleNomineeModel(
      id: json['id'] ?? '',
      playerId: json['playerId'] ?? 0,
      playerName: json['playerName'] ?? '',
      playerPhoto: json['playerPhoto'],
      position: json['position'] ?? 'FWD',
      coreStats: NomineeCoreStats.fromJson(json['coreStats'] ?? {}),
      advancedStats: json['advancedStats'] != null ? NomineeAdvancedStats.fromJson(json['advancedStats']) : null,
      aiDossier: json['aiDossier'],
      aiDossierLocked: json['aiDossierLocked'] ?? true,
      liveExitPoll: json['liveExitPoll'] != null ? LiveExitPollData.fromJson(json['liveExitPoll']) : null,
      isUserPick: json['isUserPick'] ?? false,
    );
  }
}

class UserVoteReceipt {
  final String id;
  final String nomineeId;
  final int playerId;
  final String playerName;
  final String? endorsementQuote;
  final bool isVip;
  final DateTime createdAt;

  const UserVoteReceipt({
    required this.id,
    required this.nomineeId,
    required this.playerId,
    required this.playerName,
    this.endorsementQuote,
    required this.isVip,
    required this.createdAt,
  });

  factory UserVoteReceipt.fromJson(Map<String, dynamic> json) {
    return UserVoteReceipt(
      id: json['id'] ?? '',
      nomineeId: json['nomineeId'] ?? '',
      playerId: json['playerId'] ?? 0,
      playerName: json['playerName'] ?? '',
      endorsementQuote: json['endorsementQuote'],
      isVip: json['isVip'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }
}

class VotingCycleDetailModel {
  final String id;
  final String type;
  final int clubId;
  final String clubName;
  final String? clubLogo;
  final int leagueId;
  final int season;
  final int? cycleNumber;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final String status;
  final bool isClosed;
  final int totalVotesCount;
  final bool hasVoted;
  final UserVoteReceipt? userVote;
  final bool isVip;
  final List<CycleNomineeModel> nominees;

  const VotingCycleDetailModel({
    required this.id,
    required this.type,
    required this.clubId,
    required this.clubName,
    this.clubLogo,
    required this.leagueId,
    required this.season,
    this.cycleNumber,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.status,
    required this.isClosed,
    required this.totalVotesCount,
    required this.hasVoted,
    this.userVote,
    required this.isVip,
    required this.nominees,
  });

  factory VotingCycleDetailModel.fromJson(Map<String, dynamic> json) {
    final nomRaw = (json['nominees'] as List<dynamic>?) ?? [];
    return VotingCycleDetailModel(
      id: json['id'] ?? '',
      type: json['type'] ?? 'WEEK',
      clubId: json['clubId'] ?? 0,
      clubName: json['clubName'] ?? '',
      clubLogo: json['clubLogo'],
      leagueId: json['leagueId'] ?? 0,
      season: json['season'] ?? 2026,
      cycleNumber: json['cycleNumber'],
      title: json['title'] ?? '',
      startAt: json['startAt'] != null ? DateTime.parse(json['startAt']) : DateTime.now(),
      endAt: json['endAt'] != null ? DateTime.parse(json['endAt']) : DateTime.now().add(const Duration(days: 3)),
      status: json['status'] ?? 'ACTIVE',
      isClosed: json['isClosed'] ?? false,
      totalVotesCount: json['totalVotesCount'] ?? 0,
      hasVoted: json['hasVoted'] ?? false,
      userVote: json['userVote'] != null ? UserVoteReceipt.fromJson(json['userVote']) : null,
      isVip: json['isVip'] ?? false,
      nominees: nomRaw.map((e) => CycleNomineeModel.fromJson(e)).toList(),
    );
  }
}

class VipEndorsementItem {
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final String quote;
  final bool isVip;

  const VipEndorsementItem({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.quote,
    this.isVip = true,
  });

  factory VipEndorsementItem.fromJson(Map<String, dynamic> json) {
    return VipEndorsementItem(
      userId: json['userId'] ?? '',
      displayName: json['displayName'] ?? 'VIP Supporter',
      avatarUrl: json['avatarUrl'],
      quote: json['quote'] ?? '',
      isVip: json['isVip'] ?? true,
    );
  }
}

class RunnerUpItem {
  final int rank;
  final String nomineeId;
  final int playerId;
  final String playerName;
  final String? playerPhoto;
  final String position;
  final int voteCount;
  final double percentage;
  final Map<String, dynamic>? statBasis;

  const RunnerUpItem({
    required this.rank,
    required this.nomineeId,
    required this.playerId,
    required this.playerName,
    this.playerPhoto,
    required this.position,
    required this.voteCount,
    required this.percentage,
    this.statBasis,
  });

  factory RunnerUpItem.fromJson(Map<String, dynamic> json) {
    return RunnerUpItem(
      rank: json['rank'] ?? 2,
      nomineeId: json['nomineeId'] ?? '',
      playerId: json['playerId'] ?? 0,
      playerName: json['playerName'] ?? '',
      playerPhoto: json['playerPhoto'],
      position: json['position'] ?? 'MID',
      voteCount: json['voteCount'] ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      statBasis: json['statBasis'],
    );
  }
}

class CycleResultModel {
  final String cycleId;
  final int clubId;
  final String clubName;
  final String? clubLogo;
  final int leagueId;
  final String title;
  final String status;
  final int totalVotes;
  final DateTime? computedAt;
  final RunnerUpItem? winner;
  final List<RunnerUpItem> leaderboardRunnersUp;
  final List<VipEndorsementItem> featuredEndorsements;

  const CycleResultModel({
    required this.cycleId,
    required this.clubId,
    required this.clubName,
    this.clubLogo,
    required this.leagueId,
    required this.title,
    required this.status,
    required this.totalVotes,
    this.computedAt,
    this.winner,
    required this.leaderboardRunnersUp,
    required this.featuredEndorsements,
  });

  factory CycleResultModel.fromJson(Map<String, dynamic> json) {
    final runnersRaw = (json['leaderboardRunnersUp'] as List<dynamic>?) ?? [];
    final endorseRaw = (json['featuredEndorsements'] as List<dynamic>?) ?? [];
    return CycleResultModel(
      cycleId: json['cycleId'] ?? '',
      clubId: json['clubId'] ?? 0,
      clubName: json['clubName'] ?? '',
      clubLogo: json['clubLogo'],
      leagueId: json['leagueId'] ?? 0,
      title: json['title'] ?? '',
      status: json['status'] ?? 'TALLIED',
      totalVotes: json['totalVotes'] ?? 0,
      computedAt: json['computedAt'] != null ? DateTime.tryParse(json['computedAt']) : null,
      winner: json['winner'] != null ? RunnerUpItem.fromJson(json['winner']) : null,
      leaderboardRunnersUp: runnersRaw.map((e) => RunnerUpItem.fromJson(e)).toList(),
      featuredEndorsements: endorseRaw.map((e) => VipEndorsementItem.fromJson(e)).toList(),
    );
  }
}


class ClubSquadPlayer {
  final int id;
  final String name;
  final int? number;
  final String position; // Goalkeeper, Defender, Midfielder, Attacker
  final String? photoUrl;
  final int? age;

  const ClubSquadPlayer({
    required this.id,
    required this.name,
    this.number,
    required this.position,
    this.photoUrl,
    this.age,
  });

  String get shortPosition {
    final p = position.toLowerCase();
    if (p.contains('goal')) return 'GK';
    if (p.contains('def')) return 'DEF';
    if (p.contains('mid')) return 'MID';
    if (p.contains('att') || p.contains('forw') || p.contains('wing')) return 'ATT';
    return 'MID';
  }

  factory ClubSquadPlayer.fromJson(Map<String, dynamic> json) {
    return ClubSquadPlayer(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Squad Player',
      number: json['number'] as int?,
      position: json['position'] as String? ?? 'Midfielder',
      photoUrl: json['photoUrl'] as String?,
      age: json['age'] as int?,
    );
  }
}
