import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/predictions_remote_datasource.dart';
import '../../data/models/prediction_model.dart';
import '../../data/models/transaction_model.dart';
import '../../../../core/providers/user_status_provider.dart';

class TransactionsPageState {
  final List<TransactionModel> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const TransactionsPageState({
    this.items = const [],
    this.currentPage = 0,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  TransactionsPageState copyWith({
    List<TransactionModel>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return TransactionsPageState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class TransactionsHistoryNotifier extends StateNotifier<TransactionsPageState> {
  final PredictionsRemoteDataSource _datasource;

  TransactionsHistoryNotifier(this._datasource) : super(const TransactionsPageState()) {
    loadNextPage();
  }

  Future<void> loadNextPage() async {
    final s = state;
    if (!s.hasMore || s.isLoading || s.isLoadingMore) return;

    final isFirst = s.currentPage == 0;
    state = state.copyWith(
      isLoading: isFirst,
      isLoadingMore: !isFirst,
      clearError: true,
    );

    try {
      final nextPage = s.currentPage + 1;
      final newItems = await _datasource.getMergedTransactionsPaginated(page: nextPage, limit: 10);

      state = state.copyWith(
        items: [...s.items, ...newItems],
        currentPage: nextPage,
        hasMore: newItems.length >= 10,
        isLoading: false,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    state = const TransactionsPageState();
    await loadNextPage();
  }
}

final predictionsProvider =
    StateNotifierProvider.autoDispose<TransactionsHistoryNotifier, TransactionsPageState>(
  (ref) => TransactionsHistoryNotifier(ref.read(predictionsRemoteDataSourceProvider)),
);

final predictionDetailProvider = FutureProvider.autoDispose.family<PredictionModel, String>((ref, id) async {
  return ref.read(predictionsRemoteDataSourceProvider).getPredictionDetail(id);
});

class PlacePredictionState {
  final bool isLoading;
  final String? error;
  final bool success;

  const PlacePredictionState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });
}

class PlacePredictionNotifier extends StateNotifier<PlacePredictionState> {
  final PredictionsRemoteDataSource _datasource;
  final Ref _ref;

  PlacePredictionNotifier(this._datasource, this._ref) : super(const PlacePredictionState());

  String _parseError(dynamic e) {
    if (e is DioException) {
      if (e.response?.data != null && e.response?.data is Map) {
        final msg = e.response?.data['message'];
        if (msg != null) return msg.toString();
      }
      return e.message ?? 'Network error occurred';
    }
    return e.toString();
  }

  Future<bool> placePrediction({
    required String match,
    required String prediction,
    required int coinsStaked,
    required double odds,
    int? fixtureId,
  }) async {
    state = const PlacePredictionState(isLoading: true);
    try {
      await _datasource.placePrediction(
        match: match,
        prediction: prediction,
        coinsStaked: coinsStaked,
        odds: odds,
        fixtureId: fixtureId,
      );
      state = const PlacePredictionState(success: true);
      _ref.invalidate(predictionsProvider);
      _ref.read(userStatusProvider.notifier).refresh();
      return true;
    } catch (e) {
      state = PlacePredictionState(error: _parseError(e));
      return false;
    }
  }
}

final placePredictionNotifierProvider =
    StateNotifierProvider<PlacePredictionNotifier, PlacePredictionState>((ref) {
  return PlacePredictionNotifier(ref.read(predictionsRemoteDataSourceProvider), ref);
});
