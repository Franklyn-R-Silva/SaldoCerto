// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../core/widgets/async_value_view.dart';
import '../domain/company_category.dart';
import 'company_categories_controller.dart';

/// Manage the active company's categories (list / add / delete).
class CompanyCategoriesScreen extends ConsumerWidget {
  const CompanyCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(companyCategoriesControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyCategories)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add_rounded),
      ),
      body: AsyncValueView<List<CompanyCategory>>(
        value: async,
        onRetry: () => ref.invalidate(companyCategoriesControllerProvider),
        data: (cats) {
          if (cats.isEmpty) {
            return Center(child: Text(l10n.companyNoCategories));
          }
          return ListView.separated(
            itemCount: cats.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final c = cats[i];
              return ListTile(
                leading: CircleAvatar(
                    radius: 12, backgroundColor: Color(c.color)),
                title: Text(c.name),
                trailing: IconButton(
                  tooltip: l10n.companyDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => ref
                      .read(companyCategoriesControllerProvider.notifier)
                      .remove(c.id),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.companyNewCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.companyCategoryName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.companySave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    await ref.read(companyCategoriesControllerProvider.notifier).add(name: name);
  }
}
