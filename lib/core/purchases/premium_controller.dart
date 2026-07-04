// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

// Project imports:
import '../logging/app_logger.dart';

/// Play/App Store product id for the one-time "remove ads" purchase. Must match
/// the non-consumable product created in the Play Console.
const kRemoveAdsProductId = 'premium_remove_ads';

/// Snapshot of the user's premium (ads-removed) status and the store state.
class PremiumState {
  const PremiumState({
    this.isPremium = false,
    this.available = false,
    this.price,
    this.loading = true,
    this.purchasePending = false,
    this.error,
  });

  /// The remove-ads product is owned (purchased or restored).
  final bool isPremium;

  /// The store is reachable and the product was found (so it can be bought).
  final bool available;

  /// Localized price string for the product (e.g. `R$ 5,00`), if known.
  final String? price;

  /// Still querying the store on startup.
  final bool loading;

  /// A purchase flow is in progress (waiting on the store UI / processing).
  final bool purchasePending;

  final Object? error;

  PremiumState copyWith({
    bool? isPremium,
    bool? available,
    String? price,
    bool? loading,
    bool? purchasePending,
    Object? error,
  }) =>
      PremiumState(
        isPremium: isPremium ?? this.isPremium,
        available: available ?? this.available,
        price: price ?? this.price,
        loading: loading ?? this.loading,
        purchasePending: purchasePending ?? this.purchasePending,
        error: error,
      );
}

final premiumControllerProvider =
    NotifierProvider<PremiumController, PremiumState>(PremiumController.new);

/// Owns the in-app purchase lifecycle for the "remove ads" product: queries the
/// store, restores past purchases, and drives buy/restore. Play Billing is the
/// source of truth — the purchase is tied to the Google account and restorable.
class PremiumController extends Notifier<PremiumState> {
  // Lazy so tests can override [build] without touching the platform channel.
  late final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;

  @override
  PremiumState build() {
    ref.onDispose(() => _sub?.cancel());
    unawaited(_init());
    return const PremiumState();
  }

  Future<void> _init() async {
    // No IAP on web; treat as "not premium, store unavailable".
    if (kIsWeb) {
      state = const PremiumState(loading: false, available: false);
      return;
    }
    try {
      if (!await _iap.isAvailable()) {
        state = const PremiumState(loading: false, available: false);
        return;
      }
      _sub = _iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) => state = state.copyWith(error: e),
      );
      final resp = await _iap.queryProductDetails({kRemoveAdsProductId});
      _product =
          resp.productDetails.isNotEmpty ? resp.productDetails.first : null;
      state = state.copyWith(
        loading: false,
        available: _product != null,
        price: _product?.price,
      );
      // Re-grant premium on a fresh install / new device (fires purchaseStream).
      await _iap.restorePurchases();
    } catch (e, s) {
      log.w('IAP indisponível', error: e, stackTrace: s);
      state = state.copyWith(loading: false, available: false, error: e);
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID == kRemoveAdsProductId) {
        switch (p.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            state = state.copyWith(
                isPremium: true, purchasePending: false, loading: false);
          case PurchaseStatus.pending:
            state = state.copyWith(purchasePending: true);
          case PurchaseStatus.error:
            state = state.copyWith(purchasePending: false, error: p.error);
          case PurchaseStatus.canceled:
            state = state.copyWith(purchasePending: false);
        }
      }
      // Always finish a completed/failed transaction so the store stops
      // re-delivering it.
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
  }

  /// Launches the store purchase flow for the remove-ads product.
  Future<void> buy() async {
    final product = _product;
    if (product == null) return;
    state = state.copyWith(purchasePending: true, error: null);
    try {
      await _iap.buyNonConsumable(
          purchaseParam: PurchaseParam(productDetails: product));
    } catch (e) {
      state = state.copyWith(purchasePending: false, error: e);
    }
  }

  /// Restores a previous purchase (e.g. on a new device).
  Future<void> restore() => _iap.restorePurchases();
}

/// Plain boolean gate for the ad widgets and paywall.
final isPremiumProvider =
    Provider<bool>((ref) => ref.watch(premiumControllerProvider).isPremium);
