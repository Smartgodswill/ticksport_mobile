import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/spin_balance_model.dart';
import '../../data/models/spin_result_model.dart';
import '../../data/datasources/spin_datasource.dart';
import '../../../../core/providers/user_status_provider.dart';

class SpinState {
  final SpinBalanceModel? balance;
  final List<SpinResultModel> history;
  final bool isLoading;
  final bool isSpinning;
  final String? error;
  final SpinResultModel? lastSpinResult;

  const SpinState({
    this.balance,
    this.history = const [],
    this.isLoading = false,
    this.isSpinning = false,
    this.error,
    this.lastSpinResult,
  });

  SpinState copyWith({
    SpinBalanceModel? balance,
    List<SpinResultModel>? history,
    bool? isLoading,
    bool? isSpinning,
    String? error,
    SpinResultModel? lastSpinResult,
    bool clearError = false,
    bool clearLastResult = false,
  }) {
    return SpinState(
      balance: balance ?? this.balance,
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      isSpinning: isSpinning ?? this.isSpinning,
      error: clearError ? null : (error ?? this.error),
      lastSpinResult: clearLastResult ? null : (lastSpinResult ?? this.lastSpinResult),
    );
  }
}

class SpinNotifier extends StateNotifier<SpinState> {
  final SpinDatasource _datasource;
  final Ref _ref;

  SpinNotifier(this._datasource, this._ref) : super(const SpinState()) {
    init();
  }

  Future<void> init() async {
    await Future.wait([
      refreshBalance(),
      refreshHistory(),
    ]);
  }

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

  Future<void> refreshBalance() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final balance = await _datasource.getBalance();
      state = state.copyWith(balance: balance, isLoading: false);
      _ref.read(userStatusProvider.notifier).refresh();
    } catch (e) {
      state = state.copyWith(error: _parseError(e), isLoading: false);
    }
  }

  Future<void> refreshHistory() async {
    try {
      final history = await _datasource.getHistory();
      state = state.copyWith(history: history);
    } catch (e) {
      // Don't override primary error for background history fetch
    }
  }

  void clearLastResult() {
    state = state.copyWith(clearLastResult: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<SpinResultModel?> spin() async {
    if (state.isSpinning) return null;
    state = state.copyWith(isSpinning: true, error: null, clearLastResult: true);
    try {
      final result = await _datasource.spin();
      state = state.copyWith(lastSpinResult: result, isSpinning: false);
      return result;
    } catch (e) {
      state = state.copyWith(error: _parseError(e), isSpinning: false);
      return null;
    }
  }

  Future<bool> watchAd() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _datasource.watchAd();
      await init(); // Refresh both balance and history
      return true;
    } catch (e) {
      state = state.copyWith(error: _parseError(e), isLoading: false);
      return false;
    }
  }

  Future<bool> purchaseCoins(String packageId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _datasource.purchaseCoins(packageId);
      await init(); // Refresh both balance and history
      return true;
    } catch (e) {
      state = state.copyWith(error: _parseError(e), isLoading: false);
      return false;
    }
  }

  Future<bool> convertCoins(int coins) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _datasource.convertCoins(coins);
      await init(); // Refresh both balance and history
      return true;
    } catch (e) {
      state = state.copyWith(error: _parseError(e), isLoading: false);
      return false;
    }
  }

  Future<bool> spendBubbles() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _datasource.useBubbles();
      await init(); // Refresh both balance and history
      return true;
    } catch (e) {
      state = state.copyWith(error: _parseError(e), isLoading: false);
      return false;
    }
  }
}

final spinProvider = StateNotifierProvider<SpinNotifier, SpinState>((ref) {
  return SpinNotifier(ref.read(spinDatasourceProvider), ref);
});
