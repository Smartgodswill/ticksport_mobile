import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/matches_datasource.dart';
import '../../domain/entities/carousel_item_entity.dart';

class CarouselNotifier extends AsyncNotifier<List<CarouselItemEntity>> {
  @override
  Future<List<CarouselItemEntity>> build() async {
    final timer = Timer.periodic(const Duration(minutes: 30), (_) {
      silentRefresh();
    });

    ref.onDispose(() {
      timer.cancel();
    });

    return ref.read(matchesDatasourceProvider).getCarouselItems();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(matchesDatasourceProvider).getCarouselItems());
  }

  Future<void> silentRefresh() async {
    final result = await AsyncValue.guard(
      () => ref.read(matchesDatasourceProvider).getCarouselItems(),
    );
    if (result.hasValue) {
      state = result;
    }
  }
}

final carouselProvider = AsyncNotifierProvider<CarouselNotifier, List<CarouselItemEntity>>(
  CarouselNotifier.new,
);

final adminTokenProvider = StateProvider<String?>((ref) => null);

class AdminCarouselNotifier extends FamilyAsyncNotifier<List<CarouselItemEntity>, String> {
  @override
  Future<List<CarouselItemEntity>> build(String arg) async {
    return ref.read(matchesDatasourceProvider).getAdminCarouselItems(arg);
  }

  Future<void> refreshItems() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(matchesDatasourceProvider).getAdminCarouselItems(arg));
  }
}

final adminCarouselProvider = AsyncNotifierProviderFamily<AdminCarouselNotifier, List<CarouselItemEntity>, String>(
  AdminCarouselNotifier.new,
);
