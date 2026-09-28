import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/update_model.dart';
import '../../data/datasources/updates_datasource.dart';

class UpdatesState {
  final List<UpdateModel> items;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasMore;

  const UpdatesState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  UpdatesState copyWith({
    List<UpdateModel>? items,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasMore,
  }) {
    return UpdatesState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class UpdatesNotifier extends StateNotifier<UpdatesState> {
  final UpdatesDatasource _datasource;

  UpdatesNotifier(this._datasource) : super(const UpdatesState()) {
    loadInitial();
  }

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _datasource.getUpdates(page: 1, limit: 20);
      state = state.copyWith(
        items: items,
        isLoading: false,
        page: 1,
        hasMore: items.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    try {
      final items = await _datasource.getUpdates(page: 1, limit: 20);
      state = state.copyWith(
        items: items,
        isLoading: false,
        page: 1,
        hasMore: items.length >= 20,
      );
    } catch (_) {}
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    final nextPage = state.page + 1;
    try {
      final newItems = await _datasource.getUpdates(page: nextPage, limit: 20);
      state = state.copyWith(
        items: [...state.items, ...newItems],
        page: nextPage,
        hasMore: newItems.length >= 20,
      );
    } catch (_) {}
  }

  void incrementComments(String updateId) {
    final index = state.items.indexWhere((p) => p.id == updateId);
    if (index == -1) return;
    final post = state.items[index];
    final updated = post.copyWith(commentsCount: post.commentsCount + 1);
    final items = List<UpdateModel>.from(state.items);
    items[index] = updated;
    state = state.copyWith(items: items);
  }

  void decrementComments(String updateId) {
    final index = state.items.indexWhere((p) => p.id == updateId);
    if (index == -1) return;
    final post = state.items[index];
    final updated = post.copyWith(commentsCount: (post.commentsCount - 1).clamp(0, 999999));
    final items = List<UpdateModel>.from(state.items);
    items[index] = updated;
    state = state.copyWith(items: items);
  }

  Future<void> toggleReaction(String updateId, String emoji) async {
    final index = state.items.indexWhere((p) => p.id == updateId);
    if (index == -1) return;

    final current = state.items[index];
    final oldReaction = current.userReaction;
    final oldReactionsMap = Map<String, int>.from(current.reactions);

    // Optimistic calculation
    String? nextReaction;
    final newReactionsMap = Map<String, int>.from(oldReactionsMap);

    if (oldReaction == emoji) {
      // Toggle off
      nextReaction = null;
      newReactionsMap[emoji] = (newReactionsMap[emoji] ?? 1) - 1;
      if ((newReactionsMap[emoji] ?? 0) <= 0) {
        newReactionsMap.remove(emoji);
      }
    } else {
      // If had another reaction before, decrement that one
      if (oldReaction != null) {
        newReactionsMap[oldReaction] = (newReactionsMap[oldReaction] ?? 1) - 1;
        if ((newReactionsMap[oldReaction] ?? 0) <= 0) {
          newReactionsMap.remove(oldReaction);
        }
      }
      // Increment new emoji
      nextReaction = emoji;
      newReactionsMap[emoji] = (newReactionsMap[emoji] ?? 0) + 1;
    }

    final newTotal = newReactionsMap.values.fold(0, (a, b) => a + b);
    final optimisticPost = current.copyWith(
      userReaction: nextReaction,
      reactions: newReactionsMap,
      totalReactions: newTotal,
    );

    final updatedItems = List<UpdateModel>.from(state.items);
    updatedItems[index] = optimisticPost;
    state = state.copyWith(items: updatedItems);

    // Network call
    try {
      final res = await _datasource.reactToUpdate(updateId, emoji);
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final serverReactions = <String, int>{};
        if (data['reactions'] is Map) {
          (data['reactions'] as Map).forEach((k, v) {
            serverReactions[k.toString()] = (v as num).toInt();
          });
        }
        final confirmedPost = current.copyWith(
          userReaction: data['userReaction']?.toString(),
          reactions: serverReactions,
          totalReactions: (data['totalReactions'] as num?)?.toInt() ?? newTotal,
        );
        final freshItems = List<UpdateModel>.from(state.items);
        final freshIndex = freshItems.indexWhere((p) => p.id == updateId);
        if (freshIndex != -1) {
          freshItems[freshIndex] = confirmedPost;
          state = state.copyWith(items: freshItems);
        }
      }
    } catch (_) {
      // Rollback on network failure
      final rollbackItems = List<UpdateModel>.from(state.items);
      final rbIndex = rollbackItems.indexWhere((p) => p.id == updateId);
      if (rbIndex != -1) {
        rollbackItems[rbIndex] = current;
        state = state.copyWith(items: rollbackItems);
      }
    }
  }
}

final updatesProvider = StateNotifierProvider<UpdatesNotifier, UpdatesState>((ref) {
  final ds = ref.watch(updatesDatasourceProvider);
  return UpdatesNotifier(ds);
});
