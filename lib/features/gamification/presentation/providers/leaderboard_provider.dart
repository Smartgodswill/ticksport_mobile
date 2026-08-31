import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/datasources/gamification_datasource.dart";
import "../../data/models/leaderboard_model.dart";

final weeklyLeaderboardProvider = FutureProvider.autoDispose.family<WeeklyLeaderboardResponse, String>((ref, category) async {
  final ds = ref.read(gamificationDatasourceProvider);
  return ds.getWeeklyLeaderboard(category);
});
