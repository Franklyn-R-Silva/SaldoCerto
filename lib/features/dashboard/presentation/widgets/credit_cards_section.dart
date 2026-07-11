// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/privacy/privacy_provider.dart';
import '../../../../core/widgets/animations/animated_number.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../../../../core/widgets/info_hint.dart';
import '../../../accounts/domain/account.dart';
import '../../../accounts/presentation/account_invoice_sheet.dart';
import '../../../accounts/presentation/accounts_controller.dart';
import '../../../accounts/presentation/accounts_providers.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Credit cards with their month invoice and limit usage.
class CreditCardsSection extends ConsumerWidget {
  const CreditCardsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsControllerProvider).asData?.value ?? [];
    final cards = accounts.where((a) => a.isCard).toList();
    if (cards.isEmpty) return const SizedBox.shrink();

    final invoices = ref.watch(cardInvoiceProvider).asData?.value ?? const {};
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.credit_card_rounded,
                  size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.dashboardCreditCards,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              InfoHint(
                title: l10n.infoCreditCardsTitle,
                message: l10n.infoCreditCardsBody,
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final card in cards)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _CardTile(
                card: card,
                invoice: invoices[card.id] ?? 0,
              ),
            ),
        ],
      ),
    );
  }
}

class _CardTile extends ConsumerWidget {
  const _CardTile({required this.card, required this.invoice});
  final Account card;
  final double invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = Color(card.colorValue);
    final limit = card.creditLimit ?? 0;
    final progress =
        limit <= 0 ? 0.0 : (invoice / limit).clamp(0.0, 1.0).toDouble();
    final over = limit > 0 && invoice > limit;
    final isPrivate = ref.watch(privacyProvider);

    return AnimatedPressCard(
      onTap: () => showInvoiceSheet(context, card),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.credit_card_rounded, color: color, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InfoHint(
                            title: l10n.infoInvoiceTitle,
                            message: l10n.infoInvoiceBody,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(l10n.dashboardInvoice,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              )),
                        ],
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: isPrivate
                            ? Text(
                                Formatters.masked(),
                                key: ValueKey('hidden_${card.id}'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: over ? AppColors.expense : null,
                                ),
                              )
                            : AnimatedNumber(
                                key: ValueKey('visible_${card.id}'),
                                value: invoice,
                                formatter: Formatters.money,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: over ? AppColors.expense : null,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
              if (limit > 0) ...[
                const SizedBox(height: AppSpacing.md),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 8,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      color: over ? AppColors.expense : color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.dashboardLimit(
                          isPrivate ? Formatters.masked() : Formatters.money(limit)),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      l10n.dashboardPercentUsed((progress * 100).round()),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: over ? AppColors.expense : color,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
