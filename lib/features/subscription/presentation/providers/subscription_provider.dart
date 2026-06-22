// Subscription purchases are now handled entirely by IapNotifier in
// lib/features/iap/iap_provider.dart.
//
// The Play Store purchase flow:
//   SubscriptionPage → IapNotifier.buy() → Play Store dialog
//   → purchaseStream → IapNotifier._verifyWithBackend()
//   → POST /subscriptions/activate  { productId, purchaseToken, orderId, platform }
//   → backend verifies with Google Play Developer API → updates DB
//   → IapService.complete() tells Play Store delivery is confirmed
//
// This file is kept so existing imports don't break. It re-exports the
// shared IapState/IapNotifier so pages only need one import.
export '../../../iap/iap_provider.dart' show iapNotifierProvider, IapState, IapStatus;
