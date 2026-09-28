import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/datasources/gamification_datasource.dart";
import "../../data/models/weekly_reward_model.dart";
import "../../../../core/providers/user_status_provider.dart";

final activeWeeklyRewardProvider = FutureProvider.autoDispose<WeeklyRewardActiveResponse>((ref) async {
  final ds = ref.read(gamificationDatasourceProvider);
  return ds.getActiveWeeklyReward();
});

class WeeklyRewardNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  WeeklyRewardNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<ClaimWeeklyRewardResponse> claimReward(String rewardId) async {
    state = const AsyncValue.loading();
    try {
      final ds = _ref.read(gamificationDatasourceProvider);
      final res = await ds.claimWeeklyReward(rewardId);
      state = const AsyncValue.data(null);
      // Invalidate active reward and user status to update balance
      _ref.invalidate(activeWeeklyRewardProvider);
      _ref.invalidate(userStatusProvider);
      return res;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final weeklyRewardActionProvider = StateNotifierProvider<WeeklyRewardNotifier, AsyncValue<void>>((ref) {
  return WeeklyRewardNotifier(ref);
});
