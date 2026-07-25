// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/config/env.dart';
import '../../../core/purchases/pix_payload.dart';
import '../../../core/purchases/premium_access.dart';
import '../../../core/widgets/app_snackbar.dart';

/// The "Seja Premium" screen — the Council's Round 1 monetization: charge
/// directly via **Pix** (0% store cut) or an optional Stripe Payment Link,
/// never through store billing. Access is granted manually (mark
/// `profiles.plan = 'pro'` in Supabase) after the Pix lands, matching the
/// "Pix manual (QR + confirmação)" plan.
/// Paywall gate: if [allowed], returns true and the caller proceeds; otherwise
/// routes to the [PremiumScreen] upsell and returns false so the caller aborts
/// the blocked action. This is how the free-tier limits are enforced at each
/// "add"/"open" entry point.
bool ensurePremiumAccess(BuildContext context, {required bool allowed}) {
  if (allowed) return true;
  Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PremiumScreen()));
  return false;
}

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  /// Validation anchor price (Council: R$ 9,90 one-off).
  static const double price = 9.90;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isPremium = ref.watch(premiumUnlockedProvider);

    // Only build a Pix code when a key is configured in `.env`; otherwise the
    // Pix block is hidden (no personal key is hardcoded).
    final pixCode = Env.pixKey.isEmpty
        ? null
        : buildPixCopiaECola(
            key: Env.pixKey,
            merchantName: Env.pixMerchantName,
            merchantCity: Env.pixMerchantCity,
            amount: price,
            description: 'SaldoCerto Premium',
          );
    final stripeLink = Env.stripePaymentLink;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumTitle), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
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
              ),
              child: Icon(Icons.workspace_premium_rounded,
                  color: scheme.onPrimary, size: 36),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.premiumSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: AppSpacing.lg),

          if (isPremium)
            _AlreadyPremium(l10n: l10n)
          else ...[
            _FeatureList(l10n: l10n),
            const SizedBox(height: AppSpacing.lg),
            _PriceHeader(l10n: l10n),
            const SizedBox(height: AppSpacing.md),
            if (pixCode != null) _PixBlock(code: pixCode, l10n: l10n),
            if (stripeLink.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(stripeLink),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.credit_card_rounded),
                  label: Text(l10n.premiumStripeButton),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50)),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.premiumManualNote,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant, height: 1.3),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AlreadyPremium extends StatelessWidget {
  const _AlreadyPremium({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.income.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.income.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: AppColors.income),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(l10n.premiumAlready,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _FeatureList extends StatelessWidget {
  const _FeatureList({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      l10n.premiumFeatureReports,
      l10n.premiumFeatureGoals,
      l10n.premiumFeatureCategories,
      l10n.premiumFeatureExport,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final f in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 20, color: AppColors.income),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(f,
                      style:
                          theme.textTheme.bodyMedium?.copyWith(height: 1.3)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PriceHeader extends StatelessWidget {
  const _PriceHeader({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text('R\$ 9,90',
            style: theme.textTheme.displaySmall
                ?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary)),
        const SizedBox(width: 6),
        Text(l10n.premiumPriceLabel,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}

/// The Pix Copia-e-Cola block: the payload in a selectable box plus a copy
/// button. A bank app pastes this to pay — no QR image dependency needed.
class _PixBlock extends StatelessWidget {
  const _PixBlock({required this.code, required this.l10n});
  final String code;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pix_rounded, color: scheme.primary, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.premiumPixTitle,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.premiumPixHint,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.3)),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: SelectableText(
              code,
              maxLines: 3,
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontFamily: 'monospace', height: 1.3),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  showSuccessSnackBar(context, l10n.premiumCopied);
                }
              },
              icon: const Icon(Icons.copy_rounded),
              label: Text(l10n.premiumCopyCode),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
            ),
          ),
        ],
      ),
    );
  }
}
