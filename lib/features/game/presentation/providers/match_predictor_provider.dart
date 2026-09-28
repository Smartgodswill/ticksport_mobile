import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../data/datasources/match_predictor_datasource.dart';
import '../../../../core/utils/error_extractor.dart';

class MatchPredictorState {
  final bool isLoading;
  final bool isSubmitting;
  final String? error;
  final List<PredictorRoomModel> rooms;
  final String? userActiveRoomId;
  final PredictorRoomModel? selectedRoom;
  final Map<String, String> selectedPicks;
  final int coinBalance;
  final int jackpotPrize;
  final int entryFee;

  MatchPredictorState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
    this.rooms = const [],
    this.userActiveRoomId,
    this.selectedRoom,
    this.selectedPicks = const {},
    this.coinBalance = 0,
    this.jackpotPrize = 1000,
    this.entryFee = 20,
  });

  MatchPredictorState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? error,
    List<PredictorRoomModel>? rooms,
    String? userActiveRoomId,
    PredictorRoomModel? selectedRoom,
    bool clearSelectedRoom = false,
    Map<String, String>? selectedPicks,
    int? coinBalance,
    int? jackpotPrize,
    int? entryFee,
  }) {
    return MatchPredictorState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
      rooms: rooms ?? this.rooms,
      userActiveRoomId: userActiveRoomId ?? this.userActiveRoomId,
      selectedRoom: clearSelectedRoom ? null : (selectedRoom ?? this.selectedRoom),
      selectedPicks: selectedPicks ?? this.selectedPicks,
      coinBalance: coinBalance ?? this.coinBalance,
      jackpotPrize: jackpotPrize ?? this.jackpotPrize,
      entryFee: entryFee ?? this.entryFee,
    );
  }
}

class MatchPredictorNotifier extends StateNotifier<MatchPredictorState> {
  final MatchPredictorDatasource _datasource;
  final Ref _ref;

  MatchPredictorNotifier(this._datasource, this._ref) : super(MatchPredictorState());

  Future<void> loadRooms() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _datasource.getRooms();
      
      PredictorRoomModel? updatedSelected;
      if (state.selectedRoom != null) {
        final match = res.rooms.where((r) => r.id == state.selectedRoom!.id);
        if (match.isNotEmpty) {
          updatedSelected = match.first;
        }
      }

      final Map<String, String> syncedPicks = Map<String, String>.from(state.selectedPicks);
      if (updatedSelected != null && updatedSelected.userPicks.isNotEmpty) {
        updatedSelected.userPicks.forEach((k, v) {
          syncedPicks[k] = v;
        });
      }

      state = state.copyWith(
        isLoading: false,
        rooms: res.rooms,
        userActiveRoomId: res.userActiveRoomId,
        selectedRoom: updatedSelected,
        selectedPicks: syncedPicks,
        coinBalance: res.coinBalance,
        jackpotPrize: res.jackpotPrize,
        entryFee: res.entryFee,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorExtractor.extract(e),
      );
    }
  }

  void selectRoom(PredictorRoomModel room) {
    final Map<String, String> existingPicks = {};
    
    // 1. Direct map
    room.userPicks.forEach((k, v) {
      existingPicks[k] = v;
    });

    // 2. Map by fixture index if fixture IDs differ
    if (existingPicks.isNotEmpty && room.fixtures.isNotEmpty) {
      final pickValues = room.userPicks.values.toList();
      for (int i = 0; i < room.fixtures.length; i++) {
        final fix = room.fixtures[i];
        if (!existingPicks.containsKey(fix.id) && i < pickValues.length) {
          existingPicks[fix.id] = pickValues[i];
        }
      }
    }

    state = state.copyWith(
      selectedRoom: room,
      clearSelectedRoom: false,
      selectedPicks: existingPicks,
    );
  }

  void clearSelectedRoom() {
    state = state.copyWith(
      clearSelectedRoom: true,
      selectedPicks: const {},
    );
  }

  void selectPick(String matchId, String pick) {
    final updated = Map<String, String>.from(state.selectedPicks);
    if (updated[matchId] == pick) {
      updated.remove(matchId);
    } else {
      updated[matchId] = pick;
    }
    state = state.copyWith(selectedPicks: updated);
  }

  Future<bool> submitPredictions(String roomId) async {
    if (state.selectedPicks.length != 5) {
      state = state.copyWith(error: 'Please make all 5 match predictions.');
      return false;
    }

    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final res = await _datasource.submitRoomPicks(
        roomId: roomId,
        picks: state.selectedPicks,
      );

      _ref.invalidate(userStatusProvider);
      await loadRooms();

      state = state.copyWith(isSubmitting: false);
      return res['success'] == true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: ErrorExtractor.extract(e),
      );
      return false;
    }
  }

  Future<void> reactToRoom(String roomId, String emoji) async {
    final currentRooms = [...state.rooms];
    final roomIndex = currentRooms.indexWhere((r) => r.id == roomId);
    if (roomIndex != -1) {
      final targetRoom = currentRooms[roomIndex];
      final currentCounts = Map<String, int>.from(targetRoom.reactions);
      final prevEmoji = targetRoom.userReaction;

      if (prevEmoji == emoji) {
        currentCounts[emoji] = (currentCounts[emoji] ?? 1) - 1;
        currentRooms[roomIndex] = targetRoom.copyWith(
          reactions: currentCounts,
          clearUserReaction: true,
          totalReactions: (targetRoom.totalReactions - 1).clamp(0, 999999),
        );
      } else {
        if (prevEmoji != null) {
          currentCounts[prevEmoji] = (currentCounts[prevEmoji] ?? 1) - 1;
        }
        currentCounts[emoji] = (currentCounts[emoji] ?? 0) + 1;
        currentRooms[roomIndex] = targetRoom.copyWith(
          reactions: currentCounts,
          userReaction: emoji,
          totalReactions: prevEmoji == null ? targetRoom.totalReactions + 1 : targetRoom.totalReactions,
        );
      }

      state = state.copyWith(
        rooms: currentRooms,
        selectedRoom: state.selectedRoom?.id == roomId ? currentRooms[roomIndex] : state.selectedRoom,
      );
    }

    try {
      await _datasource.reactToRoom(roomId: roomId, emoji: emoji);
    } catch (_) {
      await loadRooms();
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final matchPredictorProvider =
    StateNotifierProvider<MatchPredictorNotifier, MatchPredictorState>((ref) {
  final ds = ref.watch(matchPredictorDatasourceProvider);
  return MatchPredictorNotifier(ds, ref);
});
