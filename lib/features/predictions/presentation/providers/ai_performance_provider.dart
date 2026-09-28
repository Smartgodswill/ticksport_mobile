import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/models/ai_performance_model.dart';

final aiPerformanceSummaryProvider = FutureProvider<AiPerformanceSummary>((ref) async {
  final dio = ref.watch(dioClientProvider);
  final res = await dio.get('/ai-predictions/stats/summary');
  final data = res.data;
  if (data['success'] == true && data['data'] != null) {
    return AiPerformanceSummary.fromJson(data['data'] as Map<String, dynamic>);
  }
  return const AiPerformanceSummary(
    hasData: false,
    minSampleReached: false,
    totalSettled: 0,
    totalWon: 0,
    totalLost: 0,
    accuracyRate: 0,
    winRate: 0,
    forecastStreak: 0,
    currentStreak: 0,
    streakLeague: null,
    activeForecastsCount: 0,
    activeLeaguesCount: 0,
    activeMatchesCount: 0,
    activeLeagues: [],
    leagueBreakdown: [],
  );
});

final aiUpcomingForecastsProvider = FutureProvider<List<AiMatchForecast>>((ref) async {
  final dio = ref.watch(dioClientProvider);
  final res = await dio.get('/ai-predictions/stats/upcoming');
  final data = res.data;
  if (data['success'] == true && data['data'] is List) {
    return (data['data'] as List)
        .map((e) => AiMatchForecast.fromJson(e as Map<String, dynamic>))
        .toList();
  }
  return [];
});

final aiVerifiedHistoryProvider = FutureProvider.family<List<AiVerifiedPick>, int?>((ref, leagueId) async {
  final dio = ref.watch(dioClientProvider);
  final params = <String, dynamic>{'page': 1, 'limit': 25};
  if (leagueId != null) params['leagueId'] = leagueId;

  final res = await dio.get('/ai-predictions/stats/history', queryParameters: params);
  final data = res.data;
  if (data['success'] == true && data['data'] != null && data['data']['items'] is List) {
    return (data['data']['items'] as List)
        .map((e) => AiVerifiedPick.fromJson(e as Map<String, dynamic>))
        .toList();
  }
  return [];
});
