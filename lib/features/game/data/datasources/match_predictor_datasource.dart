import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';

class PredictorFixtureModel {
  final String id;
  final int fixtureId;
  final String homeTeam;
  final String awayTeam;
  final String? homeLogo;
  final String? awayLogo;
  final String league;
  final int leagueId;
  final String matchTime;
  final String startAt;
  final String? venue;
  final String status;
  final int? homeScore;
  final int? awayScore;

  PredictorFixtureModel({
    required this.id,
    required this.fixtureId,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    required this.league,
    required this.leagueId,
    required this.matchTime,
    required this.startAt,
    this.venue,
    required this.status,
    this.homeScore,
    this.awayScore,
  });

  factory PredictorFixtureModel.fromJson(Map<String, dynamic> json) {
    return PredictorFixtureModel(
      id: json['id']?.toString() ?? '',
      fixtureId: (json['fixtureId'] as num?)?.toInt() ?? 0,
      homeTeam: json['homeTeam'] ?? 'Team A',
      awayTeam: json['awayTeam'] ?? 'Team B',
      homeLogo: json['homeLogo'],
      awayLogo: json['awayLogo'],
      league: json['league'] ?? 'Football',
      leagueId: (json['leagueId'] as num?)?.toInt() ?? 0,
      matchTime: json['matchTime'] ?? '',
      startAt: json['startAt'] ?? '',
      venue: json['venue'],
      status: json['status'] ?? 'NS',
      homeScore: (json['homeScore'] as num?)?.toInt(),
      awayScore: (json['awayScore'] as num?)?.toInt(),
    );
  }
}

class PredictorRoomModel {
  final String id;
  final int roomNumber;
  final String title;
  final String subtitle;
  final String dateRange;
  final String firstKickoffTime;
  final String finalPayoutTime;
  final int lockCountdownSeconds;
  final int entryFee;
  final int jackpotPrize;
  final bool isOpen;
  final bool isLocked;
  final bool hasStartedMatches;
  final int startedMatchesCount;
  final bool canEditPicks;
  final List<String> clubLogos;
  final List<PredictorFixtureModel> fixtures;
  final Map<String, int> reactions;
  final int totalReactions;
  final String? userReaction;
  final bool userSubmitted;
  final bool isUserActiveInOtherRoom;
  final Map<String, String> userPicks;
  final String? settlementStatus;
  final int coinsWon;

  PredictorRoomModel({
    required this.id,
    required this.roomNumber,
    required this.title,
    required this.subtitle,
    required this.dateRange,
    required this.firstKickoffTime,
    required this.finalPayoutTime,
    required this.lockCountdownSeconds,
    required this.entryFee,
    required this.jackpotPrize,
    required this.isOpen,
    required this.isLocked,
    required this.hasStartedMatches,
    required this.startedMatchesCount,
    required this.canEditPicks,
    required this.clubLogos,
    required this.fixtures,
    required this.reactions,
    required this.totalReactions,
    this.userReaction,
    required this.userSubmitted,
    this.isUserActiveInOtherRoom = false,
    required this.userPicks,
    this.settlementStatus,
    this.coinsWon = 0,
  });

  factory PredictorRoomModel.fromJson(Map<String, dynamic> json) {
    final rawFixtures = json['fixtures'] as List<dynamic>? ?? [];
    final fixtures = rawFixtures
        .map((f) => PredictorFixtureModel.fromJson(f as Map<String, dynamic>))
        .toList();

    final rawLogos = json['clubLogos'] as List<dynamic>? ?? [];
    final clubLogos = rawLogos.map((l) => l.toString()).toList();

    final rawReactions = json['reactions'] as Map<String, dynamic>? ?? {};
    final reactions = rawReactions.map((k, v) => MapEntry(k, (v as num).toInt()));

    final rawPicks = json['userPicks'] as Map<String, dynamic>? ?? {};
    final userPicks = rawPicks.map((k, v) => MapEntry(k, v.toString()));

    return PredictorRoomModel(
      id: json['id'] ?? '',
      roomNumber: (json['roomNumber'] as num?)?.toInt() ?? 1,
      title: json['title'] ?? 'Arena',
      subtitle: json['subtitle'] ?? '',
      dateRange: json['dateRange'] ?? 'Thu – Sun',
      firstKickoffTime: json['firstKickoffTime'] ?? 'Upcoming',
      finalPayoutTime: json['finalPayoutTime'] ?? 'End of Round',
      lockCountdownSeconds: (json['lockCountdownSeconds'] as num?)?.toInt() ?? 0,
      entryFee: (json['entryFee'] as num?)?.toInt() ?? 20,
      jackpotPrize: (json['jackpotPrize'] as num?)?.toInt() ?? 1000,
      isOpen: json['isOpen'] ?? true,
      isLocked: json['isLocked'] ?? false,
      hasStartedMatches: json['hasStartedMatches'] ?? false,
      startedMatchesCount: (json['startedMatchesCount'] as num?)?.toInt() ?? 0,
      canEditPicks: json['canEditPicks'] ?? false,
      clubLogos: clubLogos,
      fixtures: fixtures,
      reactions: reactions,
      totalReactions: (json['totalReactions'] as num?)?.toInt() ?? 0,
      userReaction: json['userReaction'],
      userSubmitted: json['userSubmitted'] ?? false,
      isUserActiveInOtherRoom: json['isUserActiveInOtherRoom'] ?? false,
      userPicks: userPicks,
      settlementStatus: json['settlementStatus'],
      coinsWon: (json['coinsWon'] as num?)?.toInt() ?? 0,
    );
  }

  PredictorRoomModel copyWith({
    Map<String, int>? reactions,
    int? totalReactions,
    String? userReaction,
    bool clearUserReaction = false,
    bool? userSubmitted,
    bool? isUserActiveInOtherRoom,
    Map<String, String>? userPicks,
    bool? canEditPicks,
    int? lockCountdownSeconds,
  }) {
    return PredictorRoomModel(
      id: id,
      roomNumber: roomNumber,
      title: title,
      subtitle: subtitle,
      dateRange: dateRange,
      firstKickoffTime: firstKickoffTime,
      finalPayoutTime: finalPayoutTime,
      lockCountdownSeconds: lockCountdownSeconds ?? this.lockCountdownSeconds,
      entryFee: entryFee,
      jackpotPrize: jackpotPrize,
      isOpen: isOpen,
      isLocked: isLocked,
      hasStartedMatches: hasStartedMatches,
      startedMatchesCount: startedMatchesCount,
      canEditPicks: canEditPicks ?? this.canEditPicks,
      clubLogos: clubLogos,
      fixtures: fixtures,
      reactions: reactions ?? this.reactions,
      totalReactions: totalReactions ?? this.totalReactions,
      userReaction: clearUserReaction ? null : (userReaction ?? this.userReaction),
      userSubmitted: userSubmitted ?? this.userSubmitted,
      isUserActiveInOtherRoom: isUserActiveInOtherRoom ?? this.isUserActiveInOtherRoom,
      userPicks: userPicks ?? this.userPicks,
      settlementStatus: settlementStatus,
      coinsWon: coinsWon,
    );
  }
}

class PredictorRoomsResponse {
  final List<PredictorRoomModel> rooms;
  final int totalRooms;
  final String? userActiveRoomId;
  final int coinBalance;
  final int entryFee;
  final int jackpotPrize;

  PredictorRoomsResponse({
    required this.rooms,
    required this.totalRooms,
    this.userActiveRoomId,
    required this.coinBalance,
    required this.entryFee,
    required this.jackpotPrize,
  });

  factory PredictorRoomsResponse.fromJson(Map<String, dynamic> json) {
    final rawRooms = json['rooms'] as List<dynamic>? ?? [];
    final rooms = rawRooms
        .map((r) => PredictorRoomModel.fromJson(r as Map<String, dynamic>))
        .toList();

    return PredictorRoomsResponse(
      rooms: rooms,
      totalRooms: (json['totalRooms'] as num?)?.toInt() ?? rooms.length,
      userActiveRoomId: json['userActiveRoomId'],
      coinBalance: (json['coinBalance'] as num?)?.toInt() ?? 0,
      entryFee: (json['entryFee'] as num?)?.toInt() ?? 20,
      jackpotPrize: (json['jackpotPrize'] as num?)?.toInt() ?? 1000,
    );
  }
}

class MatchPredictorDatasource {
  final Dio _dio;
  const MatchPredictorDatasource(this._dio);

  Future<PredictorRoomsResponse> getRooms() async {
    final res = await _dio.get('/match-predictor/rooms');
    return PredictorRoomsResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> submitRoomPicks({
    required String roomId,
    required Map<String, String> picks,
  }) async {
    final res = await _dio.post(
      '/match-predictor/rooms/$roomId/submit',
      data: {'picks': picks},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> reactToRoom({
    required String roomId,
    required String emoji,
  }) async {
    final res = await _dio.post(
      '/match-predictor/rooms/$roomId/react',
      data: {'emoji': emoji},
    );
    return res.data as Map<String, dynamic>;
  }
}

final matchPredictorDatasourceProvider = Provider<MatchPredictorDatasource>((ref) {
  return MatchPredictorDatasource(ref.read(dioClientProvider));
});
