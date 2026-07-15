import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/matches_datasource.dart';
import '../../domain/entities/tournament_entity.dart';

class TournamentNotifier extends AsyncNotifier<List<TournamentEntity>> {
  @override
  Future<List<TournamentEntity>> build() async {
    // Silently refresh tournaments every 30 minutes in case the admin updates
    final timer = Timer.periodic(const Duration(minutes: 30), (_) {
      silentRefresh();
    });

    ref.onDispose(() {
      timer.cancel();
    });

    return ref.read(matchesDatasourceProvider).getTournaments();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(matchesDatasourceProvider).getTournaments(),
    );
  }

  Future<void> silentRefresh() async {
    final result = await AsyncValue.guard(
      () => ref.read(matchesDatasourceProvider).getTournaments(),
    );
    if (result.hasValue) {
      state = result;
    }
  }
}

final tournamentProvider =
    AsyncNotifierProvider<TournamentNotifier, List<TournamentEntity>>(
  TournamentNotifier.new,
);
