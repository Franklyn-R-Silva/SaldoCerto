// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/purchases/premium_controller.dart';
import '../../../core/widgets/app_snackbar.dart';

/// Opens the "remove ads" paywall: shows the one-time price, a buy button and a
/// restore link. No-op copy when already premium or when the store is offline.
Future<void> showRemoveAdsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _RemoveAdsSheet(),
  );
}

class _RemoveAdsSheet extends ConsumerWidget {
  const _RemoveAdsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final premium = ref.watch(premiumControllerProvider);

    // Close + confirm on a successful purchase; surface a purchase error.
    ref.listen(premiumControllerProvider, (prev, next) {
      if ((prev?.isPremium ?? false) == false && next.isPremium) {
        Navigator.of(context).maybePop();
        showSuccessSnackBar(context, l10n.removeAdsSuccess);
      } else if (next.error != null && prev?.error != next.error) {
        showErrorSnackBar(context, l10n.removeAdsError);
      }
    });

    final viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.sm, AppSpacing.lg,
            AppSpacing.lg + viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [scheme.primary, scheme.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.workspace_premium_rounded,
                    color: scheme.onPrimary, size: 32),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.removeAdsTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.removeAdsSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            _Benefit(text: l10n.removeAdsBenefit1),
            _Benefit(text: l10n.removeAdsBenefit2),
            _Benefit(text: l10n.removeAdsBenefit3),
            const SizedBox(height: AppSpacing.lg),
            _Action(premium: premium),
          ],
        ),
      ),
    );
  }
}

/// The primary action, which depends on the store/purchase state.
class _Action extends ConsumerWidget {
  const _Action({required this.premium});

  final PremiumState premium;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (premium.isPremium) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.income),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(l10n.removeAdsAlreadyOwned,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ],
      );
    }

    if (premium.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!premium.available) {
      return Text(
        l10n.removeAdsUnavailable,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      );
    }

    final notifier = ref.read(premiumControllerProvider.notifier);
    final label = premium.price != null
        ? l10n.removeAdsBuy(premium.price!)
        : l10n.removeAdsBuyGeneric;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: premium.purchasePending ? null : notifier.buy,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          child: premium.purchasePending
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        TextButton(
          onPressed: premium.purchasePending ? null : notifier.restore,
          child: Text(l10n.removeAdsRestore),
        ),
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
          ),
        ],
      ),
    );
  }
}
