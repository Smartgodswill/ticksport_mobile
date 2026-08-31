import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/datasources/predictions_remote_datasource.dart";
import "../../data/models/prediction_model.dart";
import "../../data/models/transaction_model.dart";
import "../../data/models/transaction_detail_model.dart";
import "../../../../core/network/dio_client.dart";
import "../../../../core/constants/api_constants.dart";
import "../../../../core/providers/user_status_provider.dart";
import "../../../../core/utils/error_extractor.dart";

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
      final newItems = await _datasource.getMergedTransactionsPaginated(page: nextPage, limit: 15);

      state = state.copyWith(
        items: [...s.items, ...newItems],
        currentPage: nextPage,
        hasMore: newItems.length >= 15,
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

final transactionDetailProvider =
    FutureProvider.autoDispose.family<TransactionDetailModel, String>((ref, id) async {
  return ref.read(predictionsRemoteDataSourceProvider).getTransactionDetail(id);
});

final userPredictionsHistoryProvider = FutureProvider.autoDispose.family<List<PredictionModel>, ({String? status, String? search})>((ref, filter) async {
  final dio = ref.read(dioClientProvider);
  final queryParams = <String, dynamic>{};
  if (filter.status != null && filter.status != "all") {
    queryParams["status"] = filter.status;
  }
  if (filter.search != null && filter.search!.trim().isNotEmpty) {
    queryParams["search"] = filter.search!.trim();
  }
  final res = await dio.get(ApiConstants.predictions, queryParameters: queryParams);
  final data = res.data;
  List<dynamic> list = [];
  if (data is List) {
    list = data;
  } else if (data is Map) {
    if (data["data"] is List) { list = data["data"]; }
    else if (data["predictions"] is List) { list = data["predictions"]; }
    else if (data["items"] is List) { list = data["items"]; }
  }
  return list.map((e) => PredictionModel.fromJson(e as Map<String, dynamic>)).toList();
});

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
    return ErrorExtractor.extract(e);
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
      _ref.invalidate(userPredictionsHistoryProvider);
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
