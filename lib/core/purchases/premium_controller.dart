// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

// Project imports:
import '../config/env.dart';
import '../logging/app_logger.dart';
import '../supabase/supabase_providers.dart';

/// Play/App Store product ids. Both are **non-consumable** (one-time) purchases
/// created in the Play Console; both remove ads, and [kProProductId] also
/// unlocks future premium features.
const kRemoveAdsProductId = 'premium_remove_ads'; // e.g. R$ 4,99 — remove ads
const kProProductId = 'premium_pro'; // e.g. R$ 9,99 — no ads + future features

const _productIds = <String>{kRemoveAdsProductId, kProProductId};

/// Snapshot of what the user owns and the store state.
class PremiumState {
  const PremiumState({
    this.adsRemoved = false,
    this.isPro = false,
    this.available = false,
    this.removeAdsPrice,
    this.proPrice,
    this.loading = true,
    this.purchasePending = false,
    this.error,
  });

  /// Ads are removed (owns the remove-ads product **or** Pro).
  final bool adsRemoved;

  /// Owns the Pro product (ads removed + future premium features).
  final bool isPro;

  /// The store is reachable and at least one product was found.
  final bool available;

  /// Localized prices (e.g. `R$ 4,99` / `R$ 9,99`), when known.
  final String? removeAdsPrice;
  final String? proPrice;

  final bool loading;
  final bool purchasePending;
  final Object? error;

  PremiumState copyWith({
    bool? adsRemoved,
    bool? isPro,
    bool? available,
    String? removeAdsPrice,
    String? proPrice,
    bool? loading,
    bool? purchasePending,
    Object? error,
  }) =>
      PremiumState(
        adsRemoved: adsRemoved ?? this.adsRemoved,
        isPro: isPro ?? this.isPro,
        available: available ?? this.available,
        removeAdsPrice: removeAdsPrice ?? this.removeAdsPrice,
        proPrice: proPrice ?? this.proPrice,
        loading: loading ?? this.loading,
        purchasePending: purchasePending ?? this.purchasePending,
        error: error,
      );
}

final premiumControllerProvider =
    NotifierProvider<PremiumController, PremiumState>(PremiumController.new);

/// Owns the in-app purchase lifecycle for the remove-ads and Pro products:
/// queries the store, restores past purchases, and drives buy/restore. Play
/// Billing is the source of truth — purchases are tied to the Google account
/// and restorable.
class PremiumController extends Notifier<PremiumState> {
  // Lazy so tests can override [build] without touching the platform channel.
  late final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  final Map<String, ProductDetails> _products = {};

  @override
  PremiumState build() {
    ref.onDispose(() => _sub?.cancel());
    // Debug-only entitlement override (see [Env.forcePlan]): grants the plan
    // locally so the premium/Pro UI can be tested without Play Billing. Gated by
    // kDebugMode, so it's dead code in release and can never grant in a
    // published app. When set, skip the store init entirely.
    final forced = _debugForcedState();
    if (forced != null) return forced;
    unawaited(_init());
    return const PremiumState();
  }

  /// Maps `--dart-define=FORCE_PLAN=free|no_ads|pro` to a [PremiumState] in
  /// debug builds; returns null (no override) in release or when unset/invalid.
  PremiumState? _debugForcedState() {
    if (!kDebugMode) return null;
    switch (Env.forcePlan) {
      case 'pro':
        return const PremiumState(
            loading: false, available: true, isPro: true, adsRemoved: true);
      case 'no_ads':
        return const PremiumState(
            loading: false, available: true, adsRemoved: true);
      case 'free':
        return const PremiumState(loading: false, available: true);
      default:
        return null;
    }
  }

  Future<void> _init() async {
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
      final resp = await _iap.queryProductDetails(_productIds);
      for (final p in resp.productDetails) {
        _products[p.id] = p;
      }
      state = state.copyWith(
        loading: false,
        available: _products.isNotEmpty,
        removeAdsPrice: _products[kRemoveAdsProductId]?.price,
        proPrice: _products[kProProductId]?.price,
      );
      // Re-grant on a fresh install / new device (fires purchaseStream).
      await _iap.restorePurchases();
    } catch (e, s) {
      log.w('IAP indisponível', error: e, stackTrace: s);
      state = state.copyWith(loading: false, available: false, error: e);
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      final owned = p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored;
      // Server-side validation (when enabled): the edge function checks the
      // token with Google Play and writes profiles.plan authoritatively.
      if (owned && Env.verifyPurchases) {
        unawaited(_verifyOnServer(p));
      }
      if (p.productID == kProProductId && owned) {
        state = state.copyWith(
            isPro: true, adsRemoved: true, purchasePending: false, loading: false);
      } else if (p.productID == kRemoveAdsProductId && owned) {
        state = state.copyWith(
            adsRemoved: true, purchasePending: false, loading: false);
      } else if (p.status == PurchaseStatus.error) {
        state = state.copyWith(purchasePending: false, error: p.error);
      } else if (p.status == PurchaseStatus.canceled) {
        state = state.copyWith(purchasePending: false);
      }
      // Finish the transaction so the store stops re-delivering it.
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
  }

  /// Launches the store purchase flow for [productId] ([kRemoveAdsProductId] or
  /// [kProProductId]).
  Future<void> buy(String productId) async {
    final product = _products[productId];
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

  /// Sends the purchase token to the `verify-purchase` edge function, which
  /// validates it with Google Play and grants the plan server-side. Best-effort:
  /// a failure (function not deployed, offline) is logged, not surfaced.
  Future<void> _verifyOnServer(PurchaseDetails p) async {
    try {
      await ref.read(supabaseClientProvider).functions.invoke(
        'verify-purchase',
        body: {
          'productId': p.productID,
          'purchaseToken': p.verificationData.serverVerificationData,
        },
      );
    } catch (e) {
      log.w('Verificação de compra no servidor indisponível: $e');
    }
  }
}

/// Whether ads should be hidden (owns remove-ads or Pro).
final isPremiumProvider =
    Provider<bool>((ref) => ref.watch(premiumControllerProvider).adsRemoved);

/// Whether Pro (future premium features) is unlocked. Not gating anything yet —
/// ready for upcoming features to check `ref.watch(isProProvider)`.
final isProProvider =
    Provider<bool>((ref) => ref.watch(premiumControllerProvider).isPro);

/// The user's current plan tier (derived from what they own).
enum PlanTier { free, noAds, pro }

final planProvider = Provider<PlanTier>((ref) {
  final s = ref.watch(premiumControllerProvider);
  if (s.isPro) return PlanTier.pro;
  if (s.adsRemoved) return PlanTier.noAds;
  return PlanTier.free;
});
