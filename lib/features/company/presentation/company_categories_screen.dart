// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/money_field.dart';
import '../domain/company_category.dart';
import '../domain/company_category_spend.dart';
import 'company_categories_controller.dart';
import 'company_providers.dart';

/// Manage the active company's categories (list / add / edit / delete) with a
/// per-category monthly-limit bar showing this month's settled spend.
class CompanyCategoriesScreen extends ConsumerWidget {
  const CompanyCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(companyCategoriesControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyCategories)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(context, ref),
        child: const Icon(Icons.add_rounded),
      ),
      body: AsyncValueView<List<CompanyCategory>>(
        value: async,
        onRetry: () => ref.invalidate(companyCategoriesControllerProvider),
        data: (cats) {
          if (cats.isEmpty) {
            return Center(child: Text(l10n.companyNoCategories));
          }
          // Sorted by spend desc; carries the limit/progress for each category.
          final spends = ref.watch(companyCategorySpendProvider);
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            itemCount: spends.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (context, i) => _CategoryTile(spend: spends[i]),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.spend});
  final CompanyCategorySpend spend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = spend.category;
    final color = Color(c.color);
    final over = spend.overBudget;

    return Card(
      margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 12, backgroundColor: color),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(c.name,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                Text(Formatters.money(spend.spent),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: over ? AppColors.expense : null,
                    )),
                IconButton(
                  tooltip: l10n.companyEditCategory,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      _showCategoryDialog(context, ref, existing: c),
                ),
                IconButton(
                  tooltip: l10n.companyDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => ref
                      .read(companyCategoriesControllerProvider.notifier)
                      .remove(c.id),
                ),
              ],
            ),
            if (spend.hasLimit) ...[
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: spend.progress,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: over ? AppColors.expense : color,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.companyCategoryLimit(
                        Formatters.money(spend.limit ?? 0)),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (over) ...[
                        const Icon(Icons.warning_amber_rounded,
                            size: 14, color: AppColors.expense),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        '${(spend.progress * 100).round()}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: over ? AppColors.expense : color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Add (when [existing] is null) or edit a category, capturing name and an
/// optional monthly limit.
Future<void> _showCategoryDialog(
  BuildContext context,
  WidgetRef ref, {
  CompanyCategory? existing,
}) async {
  final l10n = AppLocalizations.of(context);
  final nameController = TextEditingController(text: existing?.name ?? '');
  final limitController = TextEditingController(
      text: (existing?.monthlyLimit ?? 0) > 0
          ? (existing?.monthlyLimit ?? 0).toStringAsFixed(2).replaceAll('.', ',')
          : '');
  final formKey = GlobalKey<FormState>();

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(existing == null
          ? l10n.companyNewCategory
          : l10n.companyEditCategory),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration:
                  InputDecoration(labelText: l10n.companyCategoryName),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.companyCategoryName
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            MoneyField(
              controller: limitController,
              label: l10n.companyCategoryLimitField,
              // Optional: empty is allowed (no limit); a filled value must be a
              // positive amount.
              validator: (value) {
                final raw = (value ?? '').trim();
                if (raw.isEmpty) return null;
                final parsed = Formatters.parseAmount(raw);
                if (parsed == null || parsed <= 0) {
                  return l10n.txAmountPositive;
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(dialogContext).pop(true);
            }
          },
          child: Text(l10n.companySave),
        ),
      ],
    ),
  );

  final name = nameController.text.trim();
  final limitRaw = limitController.text.trim();
  nameController.dispose();
  limitController.dispose();
  if (saved != true || name.isEmpty) return;

  final limit = limitRaw.isEmpty ? null : Formatters.parseAmount(limitRaw);
  final notifier = ref.read(companyCategoriesControllerProvider.notifier);
  if (existing == null) {
    await notifier.add(name: name, monthlyLimit: limit);
  } else {
    await notifier.editCategory(id: existing.id, name: name, monthlyLimit: limit);
  }
}
