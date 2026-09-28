import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/fan_club_datasource.dart';
import '../../data/models/fan_club_model.dart';

/// Provider for list of supported leagues with active cycles
final fanClubLeaguesProvider = FutureProvider<List<FanClubLeague>>((ref) async {
  final ds = ref.watch(fanClubDatasourceProvider);
  return ds.getLeagues();
});

/// Provider for clubs in a given league
final fanClubLeagueClubsProvider = FutureProvider.family<List<FanClubTeam>, int>((ref, leagueId) async {
  final ds = ref.watch(fanClubDatasourceProvider);
  return ds.getLeagueClubs(leagueId);
});

/// Provider for single cycle details (nominees, stats, live exit poll if PRO, user vote)
final fanClubCycleDetailsProvider = FutureProvider.family<VotingCycleDetailModel, String>((ref, cycleId) async {
  final ds = ref.watch(fanClubDatasourceProvider);
  return ds.getCycleDetails(cycleId);
});

/// Provider for audited cycle results
final fanClubResultsProvider = FutureProvider.family<CycleResultModel, String>((ref, cycleId) async {
  final ds = ref.watch(fanClubDatasourceProvider);
  return ds.getCycleResults(cycleId);
});

/// Currently selected nominee ID in the voting ballot
final selectedNomineeIdProvider = StateProvider.autoDispose<String?>((ref) => null);

/// Filter category on league selection page (ALL, TOP 5, INTERNATIONAL, DOMESTIC)
final leagueFilterCategoryProvider = StateProvider<String>((ref) => 'ALL');

/// Search query provider for leagues
final leagueSearchQueryProvider = StateProvider<String>((ref) => '');

/// Search query provider for clubs
final clubSearchQueryProvider = StateProvider<String>((ref) => '');

/// State for the vote submission process

/// Provider for squad roster of a club
final clubSquadPlayersProvider = FutureProvider.family<List<ClubSquadPlayer>, int>((ref, clubId) async {
  final ds = ref.watch(fanClubDatasourceProvider);
  return ds.getClubPlayers(clubId);
});

/// Currently selected squad player in the squad roster
final selectedSquadPlayerProvider = StateProvider.autoDispose<ClubSquadPlayer?>((ref) => null);

/// Squad position filter (ALL, ATT, MID, DEF, GK)
final squadPositionFilterProvider = StateProvider.autoDispose<String>((ref) => 'ALL');

/// Squad search query
final squadSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

class VoteSubmissionState {
  final bool isLoading;
  final String? error;
  final UserVoteReceipt? voteReceipt;
  final bool isSuccess;

  const VoteSubmissionState({
    this.isLoading = false,
    this.error,
    this.voteReceipt,
    this.isSuccess = false,
  });

  VoteSubmissionState copyWith({
    bool? isLoading,
    String? error,
    UserVoteReceipt? voteReceipt,
    bool? isSuccess,
  }) {
    return VoteSubmissionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      voteReceipt: voteReceipt ?? this.voteReceipt,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class FanClubVoteNotifier extends StateNotifier<VoteSubmissionState> {
  final FanClubDatasource _datasource;
  final Ref _ref;

  FanClubVoteNotifier(this._datasource, this._ref) : super(const VoteSubmissionState());

  Future<bool> castVote({
    required String cycleId,
    required String nomineeId,
    String? endorsementQuote,
  }) async {
    state = state.copyWith(isLoading: true, error: null, isSuccess: false);
    try {
      final res = await _datasource.castVote(
        cycleId: cycleId,
        nomineeId: nomineeId,
        endorsementQuote: endorsementQuote,
      );

      final voteJson = res['data']?['vote'] ?? res['vote'];
      UserVoteReceipt? receipt;
      if (voteJson != null) {
        receipt = UserVoteReceipt.fromJson(voteJson as Map<String, dynamic>);
      }

      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        voteReceipt: receipt,
      );

      // Invalidate the cycle details so UI refreshes with hasVoted: true
      _ref.invalidate(fanClubCycleDetailsProvider(cycleId));
      _ref.invalidate(fanClubLeaguesProvider);

      return true;
    } catch (e) {
      String msg = 'Failed to submit vote. Please try again.';
      if (e.toString().contains('409') || e.toString().contains('already')) {
        msg = 'You have already voted in this cycle! Only 1 vote per cycle.';
      }
      state = state.copyWith(
        isLoading: false,
        error: msg,
        isSuccess: false,
      );
      return false;
    }
  }


  Future<bool> voteClubPlayer({
    required int clubId,
    required String playerId,
    required String playerName,
    String? playerPosition,
    String? playerPhotoUrl,
    String? endorsementQuote,
  }) async {
    state = state.copyWith(isLoading: true, error: null, isSuccess: false);
    try {
      final res = await _datasource.voteClubPlayer(
        clubId: clubId,
        playerId: playerId,
        playerName: playerName,
        playerPosition: playerPosition,
        playerPhotoUrl: playerPhotoUrl,
        endorsementQuote: endorsementQuote,
      );

      final voteReceipt = UserVoteReceipt(
        id: res['voteId']?.toString() ?? 'vote_${DateTime.now().millisecondsSinceEpoch}',
        nomineeId: res['nomineeId']?.toString() ?? playerId,
        playerId: int.tryParse(playerId) ?? 0,
        playerName: playerName,
        endorsementQuote: endorsementQuote,
        isVip: ((res['userWeight'] as num?)?.toDouble() ?? 1.0) > 1.0,
        createdAt: DateTime.now(),
      );

      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        voteReceipt: voteReceipt,
      );

      _ref.invalidate(fanClubLeaguesProvider);
      _ref.invalidate(fanClubLeagueClubsProvider);
      return true;
    } catch (e) {
      String msg = 'Failed to submit vote. Please try again.';
      if (e.toString().contains('already')) {
        msg = 'You have already voted in this voting cycle!';
      }
      state = state.copyWith(
        isLoading: false,
        error: msg,
        isSuccess: false,
      );
      return false;
    }
  }

  void reset() {
    state = const VoteSubmissionState();
  }
}

final fanClubVoteNotifierProvider = StateNotifierProvider<FanClubVoteNotifier, VoteSubmissionState>((ref) {
  final ds = ref.watch(fanClubDatasourceProvider);
  return FanClubVoteNotifier(ds, ref);
});
