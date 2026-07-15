import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/matches_datasource.dart';
import '../../domain/entities/ad_dialog_entity.dart';

class AdDialogNotifier extends AsyncNotifier<List<AdDialogEntity>> {
  @override
  Future<List<AdDialogEntity>> build() async {
    // Silently refresh the ad dialog config every 30 minutes in case of updates
    final timer = Timer.periodic(const Duration(minutes: 30), (_) {
      silentRefresh();
    });

    ref.onDispose(() {
      timer.cancel();
    });

    return ref.read(matchesDatasourceProvider).getAdDialogs();
  }
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(matchesDatasourceProvider).getAdDialogs());
  }

  Future<void> silentRefresh() async {
    final result = await AsyncValue.guard(
      () => ref.read(matchesDatasourceProvider).getAdDialogs(),
    );
    if (result.hasValue) {
      state = result;
    }
  }
}

final adDialogProvider = AsyncNotifierProvider<AdDialogNotifier, List<AdDialogEntity>>(
  AdDialogNotifier.new,
);
