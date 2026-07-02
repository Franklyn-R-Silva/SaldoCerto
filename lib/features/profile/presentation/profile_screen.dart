// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/user_avatar.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        centerTitle: true,
      ),
      body: AsyncValueView(
        value: profile,
        onRetry: () => ref.invalidate(profileProvider),
        data: (p) => _ProfileForm(profile: p),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});
  final Profile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _salary;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.fullName ?? '');
    final s = widget.profile.monthlySalary;
    _salary = TextEditingController(
        text: s <= 0 ? '' : s.toStringAsFixed(2).replaceAll('.', ','));
  }

  @override
  void dispose() {
    _name.dispose();
    _salary.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final salary = Formatters.parseAmount(_salary.text)!;

    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateSalary(salary, fullName: _name.text.trim());
      ref.invalidate(profileProvider);
      if (mounted) {
        showSuccessSnackBar(
            context, AppLocalizations.of(context).profileUpdateSuccess);
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StaggeredItem(
              index: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.lg, horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.primaryContainer,
                      Color.lerp(scheme.primaryContainer, scheme.surface, 0.3)!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Hero(
                      tag: 'user_profile_avatar',
                      child: UserAvatar(radius: 48),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _name.text.trim().isEmpty
                          ? l10n.profileDefaultName
                          : _name.text.trim(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.profileActiveAccount,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredItem(
              index: 1,
              child: Text(
                l10n.profilePersonalInfo,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.profileFullNameLabel,
                  prefixIcon: Icon(Icons.person_outline_rounded,
                      color: scheme.primary),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.profileFullNameValidation
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 3,
              child: MoneyField(
                controller: _salary,
                label: l10n.profileExpectedMonthlyIncomeLabel,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredItem(
              index: 4,
              child: AnimatedPressCard(
                onTap: _saving ? null : _save,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _saving
                        ? SizedBox(
                            key: const ValueKey('saving'),
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: scheme.onPrimary,
                            ),
                          )
                        : Text(
                            l10n.profileSaveChanges,
                            key: const ValueKey('save'),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
