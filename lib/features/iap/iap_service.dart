import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';

class IapStoreException implements Exception {
  final String message;
  const IapStoreException(this.message);
  @override
  String toString() => 'IapStoreException: $message';
}

class IapProductsNotFoundException implements Exception {
  final List<String> notFoundIDs;
  const IapProductsNotFoundException(this.notFoundIDs);
  @override
  String toString() =>
      'Products not found in Play Store: ${notFoundIDs.join(', ')}';
}

/// All Play Store subscription product IDs.
/// Coin package IDs (consumables) are fetched from the backend — anything
/// NOT in this set is treated as a consumable.
const kSubscriptionProductIds = <String>{
  'standard_monthly',
  'pro_yearly',
};

/// Thin wrapper around [InAppPurchase] that:
///   • checks store availability
///   • loads product details
///   • initiates purchases (consumables vs. non-consumables)
///   • exposes the raw purchase stream
///
/// Verification and DB update happen in [IapNotifier], NOT here.
class IapService {
  final InAppPurchase _iap;

  IapService({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance;

  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  Future<bool> isAvailable() => _iap.isAvailable();

  /// Loads product details for the given IDs from the Play Store.
  /// Throws a [IapProductsNotFoundException] if any IDs are not found
  /// or a [IapStoreException] if the Play Store returns an error.
  Future<List<ProductDetails>> loadProducts(Set<String> productIds) async {
    if (productIds.isEmpty) return [];
    final res = await _iap.queryProductDetails(productIds);

    if (res.error != null) {
      throw IapStoreException(res.error!.message);
    }
    if (res.notFoundIDs.isNotEmpty) {
      throw IapProductsNotFoundException(res.notFoundIDs);
    }
    return res.productDetails;
  }

  /// Initiates a Play Store purchase dialog.
  /// [isSubscription] controls consumable vs. non-consumable billing.
  Future<bool> purchase(
    ProductDetails product, {
    required bool isSubscription,
  }) async {
    final param = PurchaseParam(productDetails: product);
    if (isSubscription) {
      return _iap.buyNonConsumable(purchaseParam: param);
    } else {
      // autoConsume: false — we complete only after backend confirms.
      return _iap.buyConsumable(purchaseParam: param, autoConsume: false);
    }
  }

  /// Must be called once the backend has successfully verified the purchase.
  /// Completing tells the Play Store the app has delivered the entitlement.
  Future<void> complete(PurchaseDetails details) =>
      _iap.completePurchase(details);
}
