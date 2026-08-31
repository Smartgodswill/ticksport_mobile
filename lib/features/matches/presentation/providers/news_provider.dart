import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/highlight_entity.dart';
import '../../domain/entities/news_entity.dart';
import '../../data/datasources/matches_datasource.dart';

// ── News pagination state ─────────────────────────────────────────────────────

class NewsState {
  final List<NewsEntity> items;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? error;
  final int currentPage;

  const NewsState({
    this.items = const [],
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.error,
    this.currentPage = 1,
  });

  NewsState copyWith({
    List<NewsEntity>? items,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isRefreshing,
    String? error,
    int? currentPage,
  }) =>
      NewsState(
        items: items ?? this.items,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        error: error,
        currentPage: currentPage ?? this.currentPage,
      );
}

class NewsNotifier extends StateNotifier<NewsState> {
  final MatchesDatasource _datasource;

  NewsNotifier(this._datasource) : super(const NewsState()) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _datasource.getNews(page: 1);
      state = state.copyWith(
        items: result.items,
        page: 1,
        hasMore: result.hasMore,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.page + 1;
      final result = await _datasource.getNews(page: nextPage);
      if (result.items.isEmpty) {
        state = state.copyWith(hasMore: false, isLoadingMore: false);
        return;
      }

      final existingIds = state.items.map((i) => i.id).toSet();
      final newUnique = result.items.where((i) => !existingIds.contains(i.id)).toList();

      state = state.copyWith(
        items: [...state.items, ...newUnique],
        page: nextPage,
        hasMore: result.hasMore && newUnique.isNotEmpty,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> refresh() async {
    state = state.copyWith(isRefreshing: true, error: null);
    try {
      final result = await _datasource.getNews(page: 1, refresh: true);
      if (result.items.isNotEmpty) {
        state = state.copyWith(
          items: result.items,
          page: 1,
          hasMore: result.hasMore,
          isRefreshing: false,
          currentPage: 1,
        );
      } else {
        // Keep initial/existing items if empty returned
        state = state.copyWith(isRefreshing: false);
      }
    } catch (_) {
      // Fallback: keep existing news items on error without crashing or clearing feed
      state = state.copyWith(isRefreshing: false);
    }
  }

  void changePage(int newPage) {
    const pageSize = 10;
    final maxPage = (state.items.length / pageSize).ceil();
    final targetPage = newPage.clamp(1, maxPage == 0 ? 1 : maxPage);
    state = state.copyWith(currentPage: targetPage);
  }
}

final newsProvider =
    StateNotifierProvider<NewsNotifier, NewsState>((ref) {
  return NewsNotifier(ref.read(matchesDatasourceProvider));
});

class HighlightsNotifier extends AsyncNotifier<List<HighlightEntity>> {
  int _offset = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  Future<List<HighlightEntity>> build() async {
    _offset = 0;
    _hasMore = true;
    return ref.read(matchesDatasourceProvider).getHighlights(offset: 0);
  }

  Future<void> refresh() async {
    _offset = 0;
    _hasMore = true;
    ref.invalidateSelf();
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;

    final current = state.valueOrNull ?? [];
    _offset += 50;

    final more = await ref
        .read(matchesDatasourceProvider)
        .getHighlights(offset: _offset);

    if (more.isEmpty) _hasMore = false;

    state = AsyncData([...current, ...more]);
    _isLoadingMore = false;
  }
}

final highlightsProvider =
    AsyncNotifierProvider<HighlightsNotifier, List<HighlightEntity>>(
        HighlightsNotifier.new);

final coinBalanceProvider = FutureProvider<int>((ref) {
  return ref.read(matchesDatasourceProvider).getCoinBalance();
});
