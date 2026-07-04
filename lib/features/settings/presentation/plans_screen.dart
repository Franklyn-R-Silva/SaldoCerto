// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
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
            child: _PlanCard(
              title: l10n.planProTitle,
              price: premium.proPrice,
              features: [
                (text: l10n.planProFeature1, included: true),
                (text: l10n.planProFeature2, included: true),
                (text: l10n.planProFeature3, included: true),
              ],
              isCurrent: plan == PlanTier.pro,
              recommended: true,
              onBuy: (plan != PlanTier.pro && premium.available && !pending)
                  ? () => notifier.buy(kProProductId)
                  : null,
              pending: pending,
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
          Center(
            child: TextButton(
              onPressed: pending ? null : notifier.restore,
              child: Text(l10n.removeAdsRestore),
            ),
          ),
        ],
      ),
    );
  }
}

typedef _Feature = ({String text, bool included});

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.features,
    required this.isCurrent,
    this.price,
    this.onBuy,
    this.recommended = false,
    this.pending = false,
  });

  final String title;
  final List<_Feature> features;
  final bool isCurrent;

  /// Store price string (e.g. `R$ 4,99`), or null when unknown.
  final String? price;
  final VoidCallback? onBuy;
  final bool recommended;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = isCurrent || recommended;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: recommended
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent ? scheme.primary : scheme.outlineVariant,
          width: accent ? 2 : 1,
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
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(l10n.plansRecommended,
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800)),
                ),
              const Spacer(),
              if (price != null)
                Text(price!,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, color: scheme.primary)),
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
                    color: f.included ? AppColors.income : scheme.outline,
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
            Row(
              children: [
                Icon(Icons.check_circle_rounded,
                    size: 20, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(l10n.planCurrent,
                    style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary, fontWeight: FontWeight.w700)),
              ],
            )
          else if (onBuy != null)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onBuy,
                style: FilledButton.styleFrom(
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
                        price != null
                            ? l10n.planChoose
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
