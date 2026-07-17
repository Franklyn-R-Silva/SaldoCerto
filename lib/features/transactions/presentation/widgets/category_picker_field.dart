// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../budget/domain/category.dart';
import '../../../budget/domain/category_icons.dart';

/// A form-styled field that shows the selected category (icon + name) and, when
/// tapped, opens a searchable bottom sheet to pick one. Replaces a plain
/// dropdown so users with many categories can type to filter instead of
/// scrolling a long menu. `null` is a first-class value ("no category"), matching
/// the app's support for uncategorized expenses.
class CategoryPickerField extends StatelessWidget {
  const CategoryPickerField({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  Category? get _selected {
    for (final c in categories) {
      if (c.id == selectedId) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = _selected;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: () async {
        final result = await showModalBottomSheet<_Picked>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          shape: const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
          ),
          builder: (_) => _CategorySearchSheet(
            categories: categories,
            selectedId: selectedId,
          ),
        );
        if (result != null) onChanged(result.id);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.txCategoryLabel,
          suffixIcon: const Icon(Icons.expand_more_rounded),
        ),
        child: Row(
          children: [
            if (selected != null) ...[
              Icon(CategoryIcons.resolve(selected.iconKey),
                  size: 20, color: Color(selected.colorValue)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(selected.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ] else
              Expanded(
                child: Text(
                  l10n.txNoCategory,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The value returned by the sheet. Wrapping in a class lets the sheet distinguish
/// "picked no-category" (a real choice) from "dismissed" (null future result).
class _Picked {
  const _Picked(this.id);
  final String? id;
}

class _CategorySearchSheet extends StatefulWidget {
  const _CategorySearchSheet({
    required this.categories,
    required this.selectedId,
  });

  final List<Category> categories;
  final String? selectedId;

  @override
  State<_CategorySearchSheet> createState() => _CategorySearchSheetState();
}

class _CategorySearchSheetState extends State<_CategorySearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final q = _query.trim().toLowerCase();
    final matches = q.isEmpty
        ? widget.categories
        : widget.categories
            .where((c) => c.name.toLowerCase().contains(q))
            .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.txCategoryLabel,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.drawerSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                // "No category" always available at the top (uncategorized is a
                // valid choice), and only when not filtering it away.
                if (q.isEmpty)
                  _CategoryTile(
                    icon: Icons.block_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    label: l10n.txNoCategory,
                    selected: widget.selectedId == null,
                    onTap: () => Navigator.pop(context, const _Picked(null)),
                  ),
                for (final c in matches)
                  _CategoryTile(
                    icon: CategoryIcons.resolve(c.iconKey),
                    color: Color(c.colorValue),
                    label: c.name,
                    selected: c.id == widget.selectedId,
                    onTap: () => Navigator.pop(context, _Picked(c.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label,
          style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
      trailing: selected
          ? Icon(Icons.check_rounded, color: theme.colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }
}
