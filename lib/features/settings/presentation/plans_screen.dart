// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/config/env.dart';
import '../../../core/purchases/premium_controller.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';

/// A conversion-focused plan picker: Free, Ad-free and Pro. The current plan is
/// marked; the others show benefits (✓/✗), the store price and a buy button.
/// Pro is highlighted as recommended. Purchases are one-time (Play Billing) and
/// restorable.
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final premium = ref.watch(premiumControllerProvider);
    final plan = ref.watch(planProvider);

    // Confirm a successful purchase; surface a purchase error.
    ref.listen(premiumControllerProvider, (prev, next) {
      final becamePaid = ((prev?.adsRemoved ?? false) == false &&
              next.adsRemoved) ||
          ((prev?.isPro ?? false) == false && next.isPro);
      if (becamePaid) {
        showSuccessSnackBar(context, l10n.removeAdsSuccess);
      } else if (next.error != null && prev?.error != next.error) {
        showErrorSnackBar(context, l10n.removeAdsError);
      }
    });

    final notifier = ref.read(premiumControllerProvider.notifier);
    final pending = premium.purchasePending;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.plansTitle), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          // Launch offer badge (set LAUNCH_OFFER=true while running a Play sale).
          if (Env.isLaunchOffer)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                l10n.plansLaunchOffer,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          // Hero.
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [scheme.primary, scheme.tertiary],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(Icons.workspace_premium_rounded,
                  color: scheme.onPrimary, size: 36),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.plansSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Pro — highlighted & recommended (shown first to anchor value).
          StaggeredItem(
            index: 0,
            child: _PulseGlow(
              color: _kGold,
              child: _PlanCard(
                title: l10n.planProTitle,
                price: premium.proPrice,
                features: [
                  (text: l10n.planProFeature1, included: true),
                  (text: l10n.planProFeatureColor, included: true),
                  (text: l10n.planProFeature2, included: true),
                  (text: l10n.planProFeature3, included: true),
                ],
                isCurrent: plan == PlanTier.pro,
                recommended: true,
                gold: true,
                onBuy: (plan != PlanTier.pro && premium.available && !pending)
                    ? () => notifier.buy(kProProductId)
                    : null,
                pending: pending,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Ad-free.
          StaggeredItem(
            index: 1,
            child: _PlanCard(
              title: l10n.planNoAdsTitle,
              price: premium.removeAdsPrice,
              features: [
                (text: l10n.planNoAdsFeature1, included: true),
                (text: l10n.planNoAdsFeature2, included: true),
              ],
              isCurrent: plan == PlanTier.noAds,
              onBuy: (plan == PlanTier.free && premium.available && !pending)
                  ? () => notifier.buy(kRemoveAdsProductId)
                  : null,
              pending: pending,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Free — baseline.
          StaggeredItem(
            index: 2,
            child: _PlanCard(
              title: l10n.planFreeTitle,
              price: l10n.planFreePrice,
              features: [
                (text: l10n.planFreeFeature1, included: true),
                (text: l10n.planFreeFeature2, included: false),
              ],
              isCurrent: plan == PlanTier.free,
            ),
          ),

          const SizedBox(height: AppSpacing.md),
          // What Pro will unlock next — justifies its price (roadmap in scope).
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.plansComingSoonTitle,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(l10n.plansComingSoon1, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(l10n.plansComingSoon2, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(l10n.plansComingSoon3, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // FAQ — removes the doubts that block the purchase.
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.plansFaqTitle,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpacing.md),
                _FaqItem(question: l10n.plansFaqQ1, answer: l10n.plansFaqA1),
                _FaqItem(question: l10n.plansFaqQ2, answer: l10n.plansFaqA2),
                _FaqItem(
                    question: l10n.plansFaqQ3,
                    answer: l10n.plansFaqA3,
                    isLast: true),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_user_outlined,
                  size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.plansReassurance,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          if (!premium.available && !premium.loading)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                l10n.removeAdsUnavailable,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

typedef _Feature = ({String text, bool included});

/// A single question/answer row in the plans FAQ.
class _FaqItem extends StatelessWidget {
  const _FaqItem({
    required this.question,
    required this.answer,
    this.isLast = false,
  });

  final String question;
  final String answer;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(answer,
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant, height: 1.35)),
        ],
      ),
    );
  }
}

/// Golden accent for the Pro plan.
const _kGold = Color(0xFFC9A227);

/// Wraps a child in a soft, slowly breathing glow to draw the eye to the Pro
/// plan. Honors the platform "reduce motion" setting (renders a static glow).
class _PulseGlow extends StatefulWidget {
  const _PulseGlow({required this.child, required this.color});

  final Widget child;
  final Color color;

  @override
  State<_PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<_PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.12 + 0.22 * t),
                blurRadius: 10 + 16 * t,
                spreadRadius: 0.5 + 1.5 * t,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.features,
    required this.isCurrent,
    this.price,
    this.onBuy,
    this.recommended = false,
    this.gold = false,
    this.pending = false,
  });

  final String title;
  final List<_Feature> features;
  final bool isCurrent;

  /// Store price string (e.g. `R$ 4,99`), or null when unknown.
  final String? price;
  final VoidCallback? onBuy;
  final bool recommended;

  /// Renders the card with a golden Pro treatment.
  final bool gold;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Pro is gold; the current plan is emphasised with a filled tint + border.
    final accent = gold ? _kGold : scheme.primary;
    final emphasised = gold || recommended || isCurrent;
    final bg = isCurrent
        ? accent.withValues(alpha: 0.14)
        : (gold
            ? _kGold.withValues(alpha: 0.09)
            : scheme.surfaceContainerLow);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: emphasised ? accent : scheme.outlineVariant,
          width: emphasised ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(width: AppSpacing.sm),
              if (recommended)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(l10n.plansRecommended,
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: gold ? Colors.black : scheme.onPrimary,
                          fontWeight: FontWeight.w800)),
                ),
              const Spacer(),
              if (price != null)
                Text(price!,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, color: accent)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final f in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    f.included
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 20,
                    color: f.included
                        ? (gold ? _kGold : AppColors.income)
                        : scheme.outline,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      f.text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.3,
                        color: f.included ? null : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          if (isCurrent)
            // Filled pill so the user instantly spots their current plan.
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, size: 20, color: accent),
                  const SizedBox(width: AppSpacing.sm),
                  Text(l10n.planCurrent,
                      style: theme.textTheme.labelLarge?.copyWith(
                          color: accent, fontWeight: FontWeight.w800)),
                ],
              ),
            )
          else if (onBuy != null)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onBuy,
                style: FilledButton.styleFrom(
                  backgroundColor: gold ? _kGold : null,
                  foregroundColor: gold ? Colors.black : null,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: pending
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(
                        // Show the value on the button, not just "Choose".
                        price != null
                            ? '${l10n.planChoose} · $price'
                            : l10n.removeAdsBuyGeneric,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
