import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/match_entity.dart';
import '../../data/datasources/matches_datasource.dart';

// ── Helpers ─────────────────────────────────────────────────────────────────

String dateKey(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);
String get todayKey => dateKey(DateTime.now());

Map<String, List<MatchEntity>> groupByLeague(List<MatchEntity> matches) {
  final map = <String, List<MatchEntity>>{};
  for (final m in matches) {
    map.putIfAbsent(m.leagueName, () => []).add(m);
  }
  return map;
}

// ── Live Matches — auto-refreshes every 30 s ────────────────────────────────

class LiveMatchesNotifier extends AsyncNotifier<List<MatchEntity>> {
  Timer? _timer;

  @override
  Future<List<MatchEntity>> build() async {
    ref.onDispose(() => _timer?.cancel());
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => ref.invalidateSelf());
    return ref.read(matchesDatasourceProvider).getLiveMatches();
  }

  Future<void> refresh() async => ref.invalidateSelf();
}

final liveMatchesProvider =
    AsyncNotifierProvider<LiveMatchesNotifier, List<MatchEntity>>(LiveMatchesNotifier.new);

// ── Fixtures — keyed by date string (yyyy-MM-dd) ────────────────────────────

final fixturesProvider = FutureProvider.family<List<MatchEntity>, String>((ref, date) {
  return ref.read(matchesDatasourceProvider).getFixtures(date);
});

// ── Match detail ─────────────────────────────────────────────────────────────

final matchDetailProvider = FutureProvider.family<MatchEntity, String>((ref, id) {
  return ref.read(matchesDatasourceProvider).getMatchById(id);
});

final matchLiveCenterProvider = FutureProvider.family<WatchMatchResult?, String>((ref, id) async {
  try {
    return await ref.read(matchesDatasourceProvider).getLiveCenter(id);
  } catch (_) {
    return null;
  }
});


final selectedLeagueFilterProvider = StateProvider<String>((ref) => 'All Matches');
final selectedScheduleDateProvider = StateProvider<String>((ref) => todayKey);
