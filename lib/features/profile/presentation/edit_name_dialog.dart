// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/profile_repository.dart';

/// Opens a small dialog to edit the display name and persists it via
/// [ProfileRepository.updateFullName], invalidating [profileProvider] so the
/// drawer/profile refresh. The name is required (same rule as sign-up).
Future<void> showEditNameDialog(
  BuildContext context, {
  required String currentName,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _EditNameDialog(currentName: currentName),
  );
}

class _EditNameDialog extends ConsumerStatefulWidget {
  const _EditNameDialog({required this.currentName});
  final String currentName;

  @override
  ConsumerState<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends ConsumerState<_EditNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.currentName);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateFullName(_name.text.trim());
      ref.invalidate(profileProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      showSuccessSnackBar(context, l10n.profileUpdateSuccess);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.editNameTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: l10n.profileFullNameLabel),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? l10n.profileFullNameValidation
              : null,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.profileSaveChanges),
        ),
      ],
    );
  }
}
