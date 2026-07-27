// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/company_repository.dart';
import '../domain/company_logos.dart';
import 'company_avatar.dart';
import 'company_providers.dart';

/// Hard ceiling for an uploaded logo, matching `file_size_limit` on the
/// `company-logos` bucket (migration 0039). The picker already downscales to
/// [_kMaxLogoEdge], so this only ever trips on a platform where the resize did
/// not happen — better a clear message than a rejected upload from the server.
const int _kMaxLogoBytes = 5 * 1024 * 1024;

/// A logo is never rendered larger than the settings preview, so 512 px is
/// plenty and keeps the upload in the tens of kilobytes on mobile data.
const double _kMaxLogoEdge = 512;

/// Lets the owner/admin give the company a face: one of the ten built-in
/// presets, a photo from the gallery, or nothing (initials).
Future<void> showCompanyLogoPickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => const _CompanyLogoPicker(),
  );
}

class _CompanyLogoPicker extends ConsumerStatefulWidget {
  const _CompanyLogoPicker();

  @override
  ConsumerState<_CompanyLogoPicker> createState() => _CompanyLogoPickerState();
}

class _CompanyLogoPickerState extends ConsumerState<_CompanyLogoPicker> {
  bool _busy = false;

  CompanyRepository get _repo => ref.read(companyRepositoryProvider);

  /// Runs [action] with the busy flag on, then refreshes the company list and
  /// closes the sheet. Every write in here goes through this so a slow network
  /// cannot produce a double submit.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      await action();
      ref.invalidate(myCompaniesProvider);
      if (!mounted) return;
      // Snackbar BEFORE the pop: `ScaffoldMessenger.of` on this sheet's context
      // would look up a deactivated widget once the route is gone.
      showSuccessSnackBar(context, l10n.companyLogoSaved);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  /// Picking a preset clears any uploaded photo — both in the row and in the
  /// bucket, so an abandoned image does not linger in storage.
  Future<void> _choosePreset(String key) {
    final company = ref.read(activeCompanyProvider);
    if (company == null) return Future.value();
    final previousUrl = company.logoUrl;
    return _run(() async {
      await _repo.setLogo(
        id: company.id,
        logoIcon: key,
        logoColor: CompanyLogos.colorOf(key),
      );
      await _repo.deleteLogoObject(previousUrl);
    });
  }

  Future<void> _uploadPhoto() async {
    final company = ref.read(activeCompanyProvider);
    if (company == null || _busy) return;
    final l10n = AppLocalizations.of(context);

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: _kMaxLogoEdge,
      maxHeight: _kMaxLogoEdge,
      imageQuality: 85,
    );
    // Cancelling the system picker is not an error.
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    if (bytes.lengthInBytes > _kMaxLogoBytes) {
      showErrorSnackBar(context, l10n.companyLogoTooLarge);
      return;
    }

    final previousUrl = company.logoUrl;
    await _run(() async {
      final url = await _repo.uploadLogo(
        companyId: company.id,
        bytes: bytes,
        extension: _extensionOf(picked.name),
      );
      // Writing the url clears logo_icon, so photo and preset never disagree.
      await _repo.setLogo(id: company.id, logoUrl: url);
      await _repo.deleteLogoObject(previousUrl);
    });
  }

  Future<void> _removeLogo() {
    final company = ref.read(activeCompanyProvider);
    if (company == null) return Future.value();
    final previousUrl = company.logoUrl;
    return _run(() async {
      // All three columns null -> the avatar falls back to the name's initials.
      await _repo.setLogo(id: company.id);
      await _repo.deleteLogoObject(previousUrl);
    });
  }

  /// The bucket only accepts jpeg/png/webp; anything else (or no extension at
  /// all, which happens on some gallery providers) is uploaded as jpg.
  static String _extensionOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0) return 'jpg';
    return switch (fileName.substring(dot + 1).toLowerCase()) {
      'png' => 'png',
      'webp' => 'webp',
      _ => 'jpg',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final company = ref.watch(activeCompanyProvider);
    final selected = company?.logoIcon ?? '';

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.companyLogoTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.companyLogoPresets,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final key in CompanyLogos.keys)
                _PresetButton(
                  logoKey: key,
                  isSelected: key == selected,
                  onTap: _busy ? null : () => _choosePreset(key),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : _uploadPhoto,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(l10n.companyLogoUpload),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.companyLogoHint,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (company?.hasLogo ?? false) ...[
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppColors.expense),
              onPressed: _busy ? null : _removeLogo,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.companyLogoRemove),
            ),
          ],
          if (_busy) ...[
            const SizedBox(height: AppSpacing.sm),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}

/// One preset in the grid: the badge exactly as it will look in the drawer,
/// ringed when it is the company's current choice.
class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.logoKey,
    required this.isSelected,
    required this.onTap,
  });

  final String logoKey;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? scheme.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: CompanyAvatar(
            name: '',
            logoIcon: logoKey,
            logoColor: CompanyLogos.colorOf(logoKey),
            radius: 24,
            showBorder: false,
          ),
        ),
      ),
    );
  }
}
