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

/// Full-screen plan picker: Free, Ad-free and Pro. The current plan is marked;
/// the others show their store price and a buy button. Purchases are one-time
/// (Play Billing) and restorable.
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final premium = ref.watch(premiumControllerProvider);
    final plan = ref.watch(planProvider);

    // Confirm a successful purchase; surface a purchase error.
    ref.listen(premiumControllerProvider, (prev, next) {
      if ((prev?.adsRemoved ?? false) == false && next.adsRemoved) {
        showSuccessSnackBar(context, l10n.removeAdsSuccess);
      } else if ((prev?.isPro ?? false) == false && next.isPro) {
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            l10n.plansSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Free — always the baseline.
          StaggeredItem(
            index: 0,
            child: _PlanCard(
              title: l10n.planFreeTitle,
              price: l10n.planFreePrice,
              description: l10n.planFreeDesc,
              isCurrent: plan == PlanTier.free,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Ad-free.
          StaggeredItem(
            index: 1,
            child: _PlanCard(
              title: l10n.planNoAdsTitle,
              price: premium.removeAdsPrice,
              description: l10n.planNoAdsDesc,
              isCurrent: plan == PlanTier.noAds,
              // Covered by Pro, so no buy button when the user is Pro.
              onBuy: (plan == PlanTier.free && premium.available && !pending)
                  ? () => notifier.buy(kRemoveAdsProductId)
                  : null,
              pending: pending,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Pro — highlighted.
          StaggeredItem(
            index: 2,
            child: _PlanCard(
              title: l10n.planProTitle,
              price: premium.proPrice,
              description: l10n.planProDesc,
              isCurrent: plan == PlanTier.pro,
              highlighted: true,
              onBuy: (plan != PlanTier.pro && premium.available && !pending)
                  ? () => notifier.buy(kProProductId)
                  : null,
              pending: pending,
            ),
          ),

          const SizedBox(height: AppSpacing.md),
          if (!premium.available && !premium.loading)
            Text(
              l10n.removeAdsUnavailable,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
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

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.description,
    required this.isCurrent,
    this.price,
    this.onBuy,
    this.highlighted = false,
    this.pending = false,
  });

  final String title;
  final String description;
  final bool isCurrent;

  /// Store price string (e.g. `R$ 4,99`), or null when unknown.
  final String? price;
  final VoidCallback? onBuy;
  final bool highlighted;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrent
              ? scheme.primary
              : (highlighted
                  ? scheme.primary.withValues(alpha: 0.4)
                  : scheme.outlineVariant),
          width: isCurrent || highlighted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const Spacer(),
              if (price != null)
                Text(price!,
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800, color: scheme.primary)),
            ],
          ),
          const SizedBox(height: 4),
          Text(description,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.3)),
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
                child: pending
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(price != null
                        ? l10n.planChoose
                        : l10n.removeAdsBuyGeneric),
              ),
            ),
        ],
      ),
    );
  }
}
