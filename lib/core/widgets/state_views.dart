// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'animations/shimmer_loading.dart';

/// Dashboard-shaped skeleton (month bar, balance card, assistant banner, period
/// cards, chart) — mirrors the real home so the loading state doesn't jump.
///
/// Pass [showMonthBar] = false when the caller already renders a real month
/// switcher above the skeleton (the dashboard does), to avoid a doubled bar.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.showMonthBar = true});

  final bool showMonthBar;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      // When nested under a caller that already pads horizontally (the
      // dashboard's ListView), don't double the inset — keep the skeleton the
      // same width as the real cards.
      padding: showMonthBar
          ? const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm)
          : EdgeInsets.zero,
      child: Column(
        children: [
          // Month switcher bar (omitted when the caller already shows one).
          if (showMonthBar) ...const [
            Center(
              child: ShimmerLoading(
                  width: 180,
                  height: 28,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadii.md))),
            ),
            SizedBox(height: AppSpacing.md),
          ],
          // Balance card.
          const ShimmerLoading(
              height: 150, borderRadius: BorderRadius.all(Radius.circular(AppRadii.xl))),
          const SizedBox(height: AppSpacing.md),
          // Assistant banner.
          const ShimmerLoading(
              height: 64, borderRadius: BorderRadius.all(Radius.circular(AppRadii.lg))),
          const SizedBox(height: AppSpacing.md),
          // Period spending cards.
          const Row(
            children: [
              Expanded(
                  child: ShimmerLoading(
                      height: 76,
                      borderRadius: BorderRadius.all(Radius.circular(AppRadii.lg)))),
              SizedBox(width: AppSpacing.md),
              Expanded(
                  child: ShimmerLoading(
                      height: 76,
                      borderRadius: BorderRadius.all(Radius.circular(AppRadii.lg)))),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Chart.
          const ShimmerLoading(
              height: 200, borderRadius: BorderRadius.all(Radius.circular(AppRadii.xl))),
        ],
      ),
    );

    // Standalone (full-screen) usage gets a bounded height from the Scaffold
    // body; make the fixed-height skeleton scroll so it never overflows in
    // short/landscape viewports. The nested variant (showMonthBar = false)
    // already lives inside the dashboard's own scrollable, so keep it a plain
    // column there to avoid nesting scrollables.
    return showMonthBar
        ? SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(), child: content)
        : content;
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon = Icons.inbox_outlined, this.action});

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: muted),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            if (action != null) ...[const SizedBox(height: AppSpacing.lg), action!],
          ],
        ),
      ),
    );
  }
}
