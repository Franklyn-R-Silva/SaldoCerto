// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/widgets/app_snackbar.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/data_management/data/backup_service.dart';
import 'package:saldocerto/features/goals/application/goals_controller.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Backup sub-page: export all data to a JSON file (share) and restore one back
/// into the current account by pasting its JSON. Restore merges by id (upsert)
/// and needs a network connection.
class DataManagementSettingsScreen extends ConsumerStatefulWidget {
  const DataManagementSettingsScreen({super.key});

  @override
  ConsumerState<DataManagementSettingsScreen> createState() => _DataManagementSettingsScreenState();
}

class _DataManagementSettingsScreenState extends ConsumerState<DataManagementSettingsScreen> {
  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final svc = ref.read(backupServiceProvider);
      if (await svc.rowCount() == 0) {
        if (mounted) showErrorSnackBar(context, l10n.dataExportEmpty);
        return;
      }
      await svc.exportAndShare(shareText: l10n.dataExportShareText);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportCsv() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final svc = ref.read(backupServiceProvider);
      if (await svc.rowCount() == 0) {
        if (mounted) showErrorSnackBar(context, l10n.dataExportEmpty);
        return;
      }
      await svc.exportTransactionsCsvAndShare(
        header: [
          l10n.dataCsvDate,
          l10n.dataCsvDescription,
          l10n.dataCsvCategory,
          l10n.dataCsvAccount,
          l10n.dataCsvType,
          l10n.dataCsvAmount,
          l10n.dataCsvTags,
        ],
        typeLabels: {'income': l10n.dataCsvTypeIncome, 'expense': l10n.dataCsvTypeExpense},
        shareText: l10n.dataExportCsvShareText,
      );
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final content = await _pasteBackup(context);
    if (content == null || content.trim().isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      final count = await ref.read(backupServiceProvider).importJson(content);
      // Refresh every feature from the server now that it holds the restored data.
      ref.invalidate(categoriesControllerProvider);
      ref.invalidate(transactionsControllerProvider);
      ref.invalidate(accountsControllerProvider);
      ref.invalidate(goalsControllerProvider);
      ref.invalidate(recurringControllerProvider);
      ref.invalidate(profileProvider);
      if (mounted) showSuccessSnackBar(context, l10n.dataImportSuccess(count));
    } on FormatException {
      if (mounted) showErrorSnackBar(context, l10n.dataImportInvalid);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSubScreen(
      title: l10n.dataManagementTitle,
      children: [
        SettingsTile(
          icon: Icons.upload_file_rounded,
          title: l10n.dataExportTitle,
          subtitle: l10n.dataExportDesc,
          onTap: _busy ? null : _export,
        ),
        const SizedBox(height: 8),
        SettingsTile(
          icon: Icons.table_view_rounded,
          title: l10n.dataExportCsvTitle,
          subtitle: l10n.dataExportCsvDesc,
          onTap: _busy ? null : _exportCsv,
        ),
        const SizedBox(height: 8),
        SettingsTile(
          icon: Icons.settings_backup_restore_rounded,
          title: l10n.dataImportTitle,
          subtitle: l10n.dataImportDesc,
          onTap: _busy ? null : _import,
        ),
        if (_busy) ...[const SizedBox(height: 16), const LinearProgressIndicator()],
      ],
    );
  }
}

/// Bottom sheet to paste a backup's JSON. Returns the text, or null if cancelled.
Future<String?> _pasteBackup(BuildContext context) {
  final controller = TextEditingController();
  // The controller outlives this function via the sheet's builder, so it can
  // only be freed once the sheet is gone — otherwise every open leaks one.
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet))),
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      final theme = Theme.of(ctx);
      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.dataImportPasteTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.dataImportPasteWarning,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: controller,
              maxLines: 8,
              minLines: 4,
              decoration: InputDecoration(
                hintText: l10n.dataImportPasteHint,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(controller.text),
              icon: const Icon(Icons.settings_backup_restore_rounded),
              label: Text(l10n.dataImportRestore),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
              ),
            ),
          ],
        ),
      );
    },
  ).whenComplete(controller.dispose);
}
