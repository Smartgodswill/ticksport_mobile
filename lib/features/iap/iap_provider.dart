import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../../core/providers/user_status_provider.dart';
import 'iap_service.dart';

// ─── State ────────────────────────────────────────────────────────────────────

enum IapStatus { idle, loading, success, error }

class IapState {
  final IapStatus status;
  final String? error;
  final String? successMessage;
  final List<ProductDetails> products;

  const IapState({
    this.status = IapStatus.idle,
    this.error,
    this.successMessage,
    this.products = const [],
  });

  IapState copyWith({
    IapStatus? status,
    String? error,
    String? successMessage,
    List<ProductDetails>? products,
  }) =>
      IapState(
        status: status ?? this.status,
        error: error,
        successMessage: successMessage,
        products: products ?? this.products,
      );
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

/// Manages the full IAP lifecycle:
///   1. Loads products from the Play Store.
///   2. Initiates a purchase dialog when the user taps Buy.
///   3. Listens to the purchase stream.
///   4. On a successful Play Store payment, sends the purchase token to the
///      backend for server-side verification with the Google Play Developer API.
///   5. Calls completePurchase() ONLY after the backend confirms — this is the
///      key security boundary: the backend never credits the user based on the
///      client's word alone.
class IapNotifier extends StateNotifier<IapState> {
  final IapService _service;
  final Dio _dio;
  final Ref _ref;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  IapNotifier(this._service, this._dio, this._ref) : super(const IapState()) {
    _listenToPurchaseStream();
  }

  // ── Purchase stream ────────────────────────────────────────────────────────

  void _listenToPurchaseStream() {
    _purchaseSub = _service.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object e) {
        state = state.copyWith(
          status: IapStatus.error,
          error: 'Purchase stream error: $e',
        );
      },
    );
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> updates) async {
    for (final details in updates) {
      switch (details.status) {
        case PurchaseStatus.pending:
          // Payment method is async (e.g. carrier billing). Keep loading.
          state = state.copyWith(status: IapStatus.loading);

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // ── Core security step ──────────────────────────────────────────
          // The purchase token comes directly from Google Play. We NEVER
          // credit the user locally — the backend calls the Google Play
          // Developer API to confirm the token is valid and not yet consumed.
          await _verifyWithBackend(details);

        case PurchaseStatus.error:
          // Play Store returned an error; the purchase was not completed.
          await _service.complete(details); // acknowledge to avoid re-delivery
          state = state.copyWith(
            status: IapStatus.error,
            error: details.error?.message ?? 'Purchase failed',
          );

        case PurchaseStatus.canceled:
          state = state.copyWith(status: IapStatus.idle);
      }
    }
  }

  /// Sends the Play Store purchase token to the backend.
  /// The backend verifies it against the Google Play Developer API,
  /// updates the DB, then we call completePurchase().
  Future<void> _verifyWithBackend(PurchaseDetails details) async {
    try {
      final token = details.verificationData.serverVerificationData;
      final productId = details.productID;
      final orderId = details.purchaseID ?? '';
      final platform = details.verificationData.source; // "google_play"

      final isSubscription = kSubscriptionProductIds.contains(productId);
      final endpoint = isSubscription
          ? ApiConstants.subscriptionActivate
          : ApiConstants.coinVerifyIap;

      final res = await _dio.post(endpoint, data: {
        'productId': productId,
        'purchaseToken': token,
        'orderId': orderId,
        'platform': platform,
      });

      if (res.data['success'] == true) {
        // Backend confirmed — now safe to tell Play Store we've delivered.
        await _service.complete(details);
        _ref.read(userStatusProvider.notifier).refresh();
        state = state.copyWith(
          status: IapStatus.success,
          successMessage: res.data['message'] as String? ??
              (isSubscription
                  ? 'Subscription activated!'
                  : 'Coins added to your balance!'),
        );
      } else {
        // Backend rejected the token — do NOT complete the purchase.
        // Play Store will re-deliver it on next app launch so we can retry.
        state = state.copyWith(
          status: IapStatus.error,
          error: res.data['message'] as String? ?? 'Verification failed',
        );
      }
    } on DioException catch (e) {
      // Network / server error — same as above: don't complete the purchase.
      state = state.copyWith(
        status: IapStatus.error,
        error: e.response?.data['message'] as String? ??
            e.message ??
            'Server error during verification',
      );
    } catch (e) {
      state = state.copyWith(
        status: IapStatus.error,
        error: 'Unexpected error: $e',
      );
    }
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Load product details for the given IDs from the Play Store.
  Future<void> loadProducts(Set<String> productIds) async {
    state = state.copyWith(status: IapStatus.loading);
    try {
      final available = await _service.isAvailable();
      if (!available) {
        state = state.copyWith(
          status: IapStatus.error,
          error: 'Google Play Store is not available on this device.',
        );
        return;
      }
      final products = await _service.loadProducts(productIds);
      state = state.copyWith(status: IapStatus.idle, products: products);
    } on IapProductsNotFoundException catch (e) {
      state = state.copyWith(
        status: IapStatus.error,
        error: 'Subscription products are not yet configured in Google Play '
            'Console. Missing IDs: ${e.notFoundIDs.join(', ')}',
      );
    } on IapStoreException catch (e) {
      state = state.copyWith(
        status: IapStatus.error,
        error: 'Play Store error: ${e.message}',
      );
    } catch (e) {
      state = state.copyWith(status: IapStatus.error, error: e.toString());
    }
  }

  /// Initiate a Play Store purchase dialog for the given product.
  Future<void> buy(ProductDetails product, {required bool isSubscription}) async {
    state = state.copyWith(status: IapStatus.loading, error: null);
    try {
      await _service.purchase(product, isSubscription: isSubscription);
      // Result comes back asynchronously through the purchase stream above.
    } catch (e) {
      state = state.copyWith(status: IapStatus.error, error: e.toString());
    }
  }

  void reset() => state = const IapState();

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final iapServiceProvider = Provider<IapService>((ref) => IapService());

final iapNotifierProvider =
    StateNotifierProvider<IapNotifier, IapState>((ref) {
  return IapNotifier(
    ref.read(iapServiceProvider),
    ref.read(dioClientProvider),
    ref,
  );
});
