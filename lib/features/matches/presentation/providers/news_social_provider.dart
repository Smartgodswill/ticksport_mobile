import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/matches_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class NewsSocialState {
  final int loveCount;
  final int goalCount;
  final int commentsCount;
  final String? userReaction;
  final bool isLoading;

  const NewsSocialState({
    this.loveCount = 0,
    this.goalCount = 0,
    this.commentsCount = 0,
    this.userReaction,
    this.isLoading = false,
  });

  NewsSocialState copyWith({
    int? loveCount,
    int? goalCount,
    int? commentsCount,
    String? userReaction,
    bool clearReaction = false,
    bool? isLoading,
  }) {
    return NewsSocialState(
      loveCount: loveCount ?? this.loveCount,
      goalCount: goalCount ?? this.goalCount,
      commentsCount: commentsCount ?? this.commentsCount,
      userReaction: clearReaction ? null : (userReaction ?? this.userReaction),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NewsSocialNotifier extends StateNotifier<NewsSocialState> {
  final MatchesDatasource _datasource;
  final String newsId;

  NewsSocialNotifier(this._datasource, this.newsId) : super(const NewsSocialState()) {
    fetchSocial();
  }

  Future<void> fetchSocial() async {
    try {
      final data = await _datasource.getNewsSocial(newsId);
      state = state.copyWith(
        loveCount: data.loveCount,
        goalCount: data.goalCount,
        commentsCount: data.commentsCount,
        userReaction: data.userReaction,
        clearReaction: data.userReaction == null,
      );
    } catch (_) {}
  }

  Future<void> toggleReaction(String type) async {
    final current = state.userReaction;
    var loves = state.loveCount;
    var goals = state.goalCount;

    // 1. Immediate optimistic UI feedback
    if (current == type) {
      if (type == 'LOVE') loves = (loves - 1).clamp(0, 999999);
      if (type == 'GOAL') goals = (goals - 1).clamp(0, 999999);
      state = state.copyWith(
        loveCount: loves,
        goalCount: goals,
        clearReaction: true,
      );
    } else {
      if (current == 'LOVE') loves = (loves - 1).clamp(0, 999999);
      if (current == 'GOAL') goals = (goals - 1).clamp(0, 999999);

      if (type == 'LOVE') loves += 1;
      if (type == 'GOAL') goals += 1;

      state = state.copyWith(
        loveCount: loves,
        goalCount: goals,
        userReaction: type,
      );
    }

    // 2. Authoritative backend response synchronization
    try {
      final res = await _datasource.reactNews(newsId, type);
      final loveCount = (res['loveCount'] as num?)?.toInt() ?? state.loveCount;
      final goalCount = (res['goalCount'] as num?)?.toInt() ?? state.goalCount;
      final userReaction = res['userReaction'] as String?;

      state = state.copyWith(
        loveCount: loveCount,
        goalCount: goalCount,
        userReaction: userReaction,
        clearReaction: userReaction == null,
      );
    } catch (_) {
      // Re-sync with server state if request fails
      await fetchSocial();
    }
  }

  void incrementComments() {
    state = state.copyWith(commentsCount: state.commentsCount + 1);
  }
}

final newsSocialProvider =
    StateNotifierProvider.autoDispose.family<NewsSocialNotifier, NewsSocialState, String>((ref, newsId) {
  // Re-fetch social data automatically whenever active user changes
  ref.watch(authNotifierProvider.select((s) => s.user?.id));
  return NewsSocialNotifier(ref.read(matchesDatasourceProvider), newsId);
});
