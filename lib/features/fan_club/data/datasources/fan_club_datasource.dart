import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../models/fan_club_model.dart';

class FanClubDatasource {
  final Dio _dio;

  const FanClubDatasource(this._dio);

  /// List all supported leagues with active voting cycles
  Future<List<FanClubLeague>> getLeagues() async {
    final response = await _dio.get('/fan-clubs/leagues');
    final raw = response.data;
    if (raw is List) {
      return raw.map((e) => FanClubLeague.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  /// List all clubs in a league with active cycle preview
  Future<List<FanClubTeam>> getLeagueClubs(int leagueId) async {
    final response = await _dio.get('/fan-clubs/leagues/$leagueId/clubs');
    final raw = response.data;
    if (raw is List) {
      return raw.map((e) => FanClubTeam.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  /// Get voting cycles for a club
  Future<List<VotingCycleDetailModel>> getClubCycles(int clubId) async {
    final response = await _dio.get('/fan-clubs/clubs/$clubId/cycles');
    final raw = response.data;
    if (raw is List) {
      return raw.map((e) => VotingCycleDetailModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  /// Get details of a single voting cycle (nominees, stats, user vote)
  Future<VotingCycleDetailModel> getCycleDetails(String cycleId) async {
    final response = await _dio.get('/fan-clubs/cycles/$cycleId');
    return VotingCycleDetailModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Cast a vote in a voting cycle (1 vote per user per cycle, free for all)
  Future<Map<String, dynamic>> castVote({
    required String cycleId,
    required String nomineeId,
    String? endorsementQuote,
  }) async {
    final response = await _dio.post(
      '/fan-clubs/cycles/$cycleId/vote',
      data: {
        'nomineeId': nomineeId,
        if (endorsementQuote != null && endorsementQuote.trim().isNotEmpty)
          'endorsementQuote': endorsementQuote.trim(),
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Get audited results and podium for a cycle
  Future<CycleResultModel> getCycleResults(String cycleId) async {
    final response = await _dio.get('/fan-clubs/cycles/$cycleId/results');
    return CycleResultModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Get Club Hall of Fame history
  Future<List<Map<String, dynamic>>> getClubHistory(int clubId) async {
    final response = await _dio.get('/fan-clubs/clubs/$clubId/history');
    final raw = response.data;
    if (raw is List) {
      return raw.map((e) => e as Map<String, dynamic>).toList();
    }
    return [];
  }

  /// Get all current squad players of a club for open voting
  Future<List<ClubSquadPlayer>> getClubPlayers(int clubId) async {
    final response = await _dio.get('/fan-clubs/clubs/$clubId/players');
    final raw = response.data;
    if (raw is List) {
      return raw.map((e) => ClubSquadPlayer.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  /// Cast vote for any squad player in the current gameweek cycle
  Future<Map<String, dynamic>> voteClubPlayer({
    required int clubId,
    required String playerId,
    required String playerName,
    String? playerPosition,
    String? playerPhotoUrl,
    String? endorsementQuote,
  }) async {
    final response = await _dio.post(
      '/fan-clubs/clubs/$clubId/vote-player',
      data: {
        'playerId': playerId,
        'playerName': playerName,
        if (playerPosition != null) 'playerPosition': playerPosition,
        if (playerPhotoUrl != null) 'playerPhotoUrl': playerPhotoUrl,
        if (endorsementQuote != null && endorsementQuote.trim().isNotEmpty)
          'endorsementQuote': endorsementQuote.trim(),
      },
    );
    return response.data as Map<String, dynamic>;
  }
}

final fanClubDatasourceProvider = Provider<FanClubDatasource>((ref) {
  return FanClubDatasource(ref.read(dioClientProvider));
});
