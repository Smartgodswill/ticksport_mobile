import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../../../core/network/dio_client.dart";
import "../models/streak_model.dart";
import "../models/leaderboard_model.dart";
import "../models/weekly_reward_model.dart";

class GamificationDatasource {
  final Dio _dio;

  GamificationDatasource(this._dio);

  Future<StreakStatusModel> getStreakStatus() async {
    final res = await _dio.get("/streak/status");
    return StreakStatusModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> claimDailyStreak() async {
    final res = await _dio.post("/streak/claim");
    return res.data as Map<String, dynamic>;
  }


  Future<WeeklyRewardActiveResponse> getActiveWeeklyReward() async {
    final res = await _dio.get("/weekly-rewards/active");
    final data = res.data as Map<String, dynamic>;
    return WeeklyRewardActiveResponse.fromJson((data["data"] as Map<String, dynamic>?) ?? data);
  }

  Future<ClaimWeeklyRewardResponse> claimWeeklyReward(String rewardId) async {
    final res = await _dio.post("/weekly-rewards/$rewardId/claim");
    final data = res.data as Map<String, dynamic>;
    return ClaimWeeklyRewardResponse.fromJson((data["data"] as Map<String, dynamic>?) ?? data);
  }

  Future<WeeklyLeaderboardResponse> getWeeklyLeaderboard(String category, {int offset = 0}) async {
    final res = await _dio.get(
      "/leaderboard/weekly",
      queryParameters: {
        "category": category,
        "offset": offset,
      },
    );
    return WeeklyLeaderboardResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> triggerAdminPrizeDistribution(String adminToken) async {
    final res = await _dio.post(
      "/admin/leaderboard/distribute-prizes",
      options: Options(headers: {"Authorization": "Bearer $adminToken"}),
    );
    return res.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getAdminLeaderboardWinners(String adminToken) async {
    final res = await _dio.get(
      "/admin/leaderboard/winners",
      options: Options(headers: {"Authorization": "Bearer $adminToken"}),
    );
    return (res.data as List<dynamic>?) ?? [];
  }
}

final gamificationDatasourceProvider = Provider<GamificationDatasource>((ref) {
  return GamificationDatasource(ref.read(dioClientProvider));
});
