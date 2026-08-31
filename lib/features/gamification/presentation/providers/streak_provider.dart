import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/datasources/gamification_datasource.dart";
import "../../data/models/streak_model.dart";
import "../../../../core/providers/user_status_provider.dart";

final streakStatusProvider = FutureProvider.autoDispose<StreakStatusModel>((ref) async {
  final ds = ref.read(gamificationDatasourceProvider);
  return ds.getStreakStatus();
});

class StreakNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  StreakNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<Map<String, dynamic>?> claimReward() async {
    state = const AsyncValue.loading();
    try {
      final ds = _ref.read(gamificationDatasourceProvider);
      final res = await ds.claimDailyStreak();
      state = const AsyncValue.data(null);
      // Invalidate streak status and user status to refresh coin balances
      _ref.invalidate(streakStatusProvider);
      _ref.invalidate(userStatusProvider);
      return res;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final streakActionProvider = StateNotifierProvider<StreakNotifier, AsyncValue<void>>((ref) {
  return StreakNotifier(ref);
});
