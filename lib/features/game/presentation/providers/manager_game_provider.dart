import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/manager_game_datasource.dart';
import '../../../../core/providers/user_status_provider.dart';

class ManagerGameState {
  final ManagerStatus? status;
  final String? activeMatchId;
  final List<ActionMoment>? activeActionMoments;
  final List<SimEvent> activeEvents;
  final int currentScoreUser;
  final int currentScoreAi;
  final ActionResult? lastActionResult;
  final MatchResult? lastResult;
  final bool isLoading;
  final bool isSimulating;
  final String? error;

  const ManagerGameState({
    this.status,
    this.activeMatchId,
    this.activeActionMoments,
    this.activeEvents = const [],
    this.currentScoreUser = 0,
    this.currentScoreAi = 0,
    this.lastActionResult,
    this.lastResult,
    this.isLoading = false,
    this.isSimulating = false,
    this.error,
  });

  ManagerGameState copyWith({
    ManagerStatus? status,
    String? activeMatchId,
    List<ActionMoment>? activeActionMoments,
    List<SimEvent>? activeEvents,
    int? currentScoreUser,
    int? currentScoreAi,
    ActionResult? lastActionResult,
    MatchResult? lastResult,
    bool? isLoading,
    bool? isSimulating,
    String? error,
    bool clearError = false,
    bool clearActiveMatch = false,
    bool clearLastResult = false,
    bool clearLastActionResult = false,
  }) =>
      ManagerGameState(
        status: status ?? this.status,
        activeMatchId: clearActiveMatch ? null : (activeMatchId ?? this.activeMatchId),
        activeActionMoments: clearActiveMatch ? null : (activeActionMoments ?? this.activeActionMoments),
        activeEvents: clearActiveMatch ? const [] : (activeEvents ?? this.activeEvents),
        currentScoreUser: clearActiveMatch ? 0 : (currentScoreUser ?? this.currentScoreUser),
        currentScoreAi: clearActiveMatch ? 0 : (currentScoreAi ?? this.currentScoreAi),
        lastActionResult: clearLastActionResult ? null : (lastActionResult ?? this.lastActionResult),
        lastResult: clearLastResult ? null : (lastResult ?? this.lastResult),
        isLoading: isLoading ?? this.isLoading,
        isSimulating: isSimulating ?? this.isSimulating,
        error: clearError ? null : (error ?? this.error),
      );
}

class ManagerGameNotifier extends StateNotifier<ManagerGameState> {
  final ManagerGameDatasource _ds;
  final Ref _ref;

  ManagerGameNotifier(this._ds, this._ref) : super(const ManagerGameState()) {
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final s = await _ds.getStatus();
      state = state.copyWith(status: s, isLoading: false);
      _ref.read(userStatusProvider.notifier).refresh();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() => _loadStatus();

  Future<StartMatchResult?> startMatch(String formation, String tactic) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearActiveMatch: true,
      clearLastResult: true,
      clearLastActionResult: true,
    );
    try {
      final result = await _ds.startMatch(formation, tactic);
      final newStatus = await _ds.getStatus();
      state = state.copyWith(
        status: newStatus,
        activeMatchId: result.matchId,
        activeActionMoments: result.actionMoments,
        activeEvents: result.events,
        currentScoreUser: 0,
        currentScoreAi: 0,
        isLoading: false,
        isSimulating: true,
      );
      _ref.read(userStatusProvider.notifier).refresh();
      return result;
    } catch (e) {
      String msg = 'Something went wrong. Try again.';
      final errStr = e.toString();
      if (errStr.contains('INSUFFICIENT_COINS') || errStr.contains('402')) {
        msg = 'Not enough coins! Get more coins to play.';
      }
      state = state.copyWith(isLoading: false, error: msg);
      return null;
    }
  }

  Future<ActionResult?> submitAction(int momentIndex, String direction) async {
    final matchId = state.activeMatchId;
    if (matchId == null) {
      state = state.copyWith(error: 'No active match found');
      return null;
    }
    state = state.copyWith(isLoading: true, clearError: true, clearLastActionResult: true);
    try {
      final result = await _ds.submitAction(matchId, momentIndex, direction);
      state = state.copyWith(
        isLoading: false,
        currentScoreUser: result.scoreUser,
        currentScoreAi: result.scoreAi,
        activeEvents: result.events,
        lastActionResult: result,
      );
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<MatchResult?> finishMatch() async {
    final matchId = state.activeMatchId;
    if (matchId == null) {
      state = state.copyWith(error: 'No active match found');
      return null;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _ds.finishMatch(matchId);
      final newStatus = await _ds.getStatus();
      state = state.copyWith(
        isLoading: false,
        status: newStatus,
        lastResult: result,
        activeEvents: result.events,
        isSimulating: false,
      );
      _ref.read(userStatusProvider.notifier).refresh();
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<void> cancelMatch(String matchId) async {
    try {
      await _ds.cancelMatch(matchId);
      final newStatus = await _ds.getStatus();
      state = state.copyWith(
        status: newStatus,
        clearActiveMatch: true,
        clearLastActionResult: true,
        clearLastResult: true,
        isSimulating: false,
      );
      _ref.read(userStatusProvider.notifier).refresh();
    } catch (_) {}
  }

  void endMatchSession() {
    state = state.copyWith(
      clearActiveMatch: true,
      clearLastActionResult: true,
      clearLastResult: true,
      isSimulating: false,
    );
  }

  void clearError() => state = state.copyWith(clearError: true);
}

final managerGameProvider =
    StateNotifierProvider<ManagerGameNotifier, ManagerGameState>((ref) {
  return ManagerGameNotifier(ref.read(managerGameDatasourceProvider), ref);
});
