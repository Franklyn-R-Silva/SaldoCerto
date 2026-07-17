// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/purchases/premium_controller.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../../../settings/presentation/plans_screen.dart';

/// A discreet upsell on the dashboard, shown only to free users, nudging them to
/// the plans page. Renders nothing once ads are removed.
class RemoveAdsCard extends ConsumerWidget {
  const RemoveAdsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ads removed (Council) → this ad-removal upsell has no place. Premium is
    // sold through the paywall gates + settings entry instead.
    if (!kAdsEnabled) return const SizedBox.shrink();
    if (ref.watch(isPremiumProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedPressCard(
      pressedScale: 0.98,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadii.lg)),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PlansScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.workspace_premium_rounded,
                color: scheme.primary, size: 22),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.dashboardRemoveAdsTitle,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              l10n.dashboardRemoveAdsCta,
              style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary, fontWeight: FontWeight.w700),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}
