// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// Project imports:
import 'package:saldocerto/core/ads/ad_config.dart';
import 'package:saldocerto/core/config/feature_flags.dart';
import 'package:saldocerto/core/purchases/premium_controller.dart';

/// A bottom AdMob banner. Renders nothing when the user is premium (ads
/// removed), on web, when no ad unit id is configured, or while the ad is still
/// loading — so it never leaves an empty gap. Mounted once in the app shell.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _maybeLoad();
  }

  void _maybeLoad() {
    if (!kAdsEnabled || kIsWeb) return;
    // Don't even request an ad for premium users.
    if (ref.read(isPremiumProvider)) return;
    final unitId = AdConfig.bannerUnitId;
    if (unitId.isEmpty) return;

    final ad = BannerAd(
      adUnitId: unitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kAdsEnabled) return const SizedBox.shrink();
    // If the user becomes premium (buys mid-session), drop the ad.
    final premium = ref.watch(isPremiumProvider);
    if (premium) {
      _ad?.dispose();
      _ad = null;
      return const SizedBox.shrink();
    }
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: double.infinity,
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
