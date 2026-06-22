import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/models/world_cup_group.dart';

final worldCupStandingsProvider =
    FutureProvider<WcStandingsResult>((ref) async {
  final dio = ref.read(dioClientProvider);
  try {
    final res = await dio.get('/matches/world-cup/standings');
    return WcStandingsResult.fromJson(res.data as Map<String, dynamic>);
  } on DioException {
    // Endpoint not yet live — show fallback data and treat tournament as active.
    return WcStandingsResult(
      season: 2026,
      isActive: true,
      groups: kFallbackWcGroups,
    );
  }
});
