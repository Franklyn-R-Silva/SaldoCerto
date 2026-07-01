// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/money_field.dart';
import '../../budget/data/category_repository.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../profile/data/profile_repository.dart';

/// Preset categories offered on first run. `id` is empty — filled by the DB.
const _starters = <(String name, String icon, int color)>[
  ('Moradia', 'home', 0xFF2563EB),
  ('Alimentação', 'food', 0xFF1E8E5A),
  ('Transporte', 'transport', 0xFFE0A106),
  ('Saúde', 'health', 0xFFD64545),
  ('Lazer', 'entertainment', 0xFF7C3AED),
  ('Contas', 'bills', 0xFF0891B2),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _salary = TextEditingController();
  final _selected = <int>{0, 1, 2}; // first three pre-checked
  bool _saving = false;

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    final salary = Formatters.parseAmount(_salary.text)!;

    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).updateSalary(salary);
      final chosen = _selected
          .map((i) => _starters[i])
          .map((s) => Category(
                id: '',
                name: s.$1,
                colorValue: s.$3,
                iconKey: s.$2,
                monthlyLimit: 0,
              ))
          .toList();
      await ref.read(categoryRepositoryProvider).createMany(chosen);

      // Refresh so HomeGate advances to the main shell.
      ref.invalidate(profileProvider);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, mapError(e).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Text('Vamos começar',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.xs),
              Text('Qual é a sua renda mensal?',
                  style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.lg),
              MoneyField(
                controller: _salary,
                label: 'Renda mensal',
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Categorias iniciais',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: AppSpacing.xs),
              Text('Escolha algumas para organizar seus gastos. '
                  'Você pode ajustar depois.',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (var i = 0; i < _starters.length; i++)
                    FilterChip(
                      selected: _selected.contains(i),
                      onSelected: (on) => setState(() {
                        on ? _selected.add(i) : _selected.remove(i);
                      }),
                      avatar: Icon(
                        CategoryIcons.resolve(_starters[i].$2),
                        color: Color(_starters[i].$3),
                        size: 20,
                      ),
                      label: Text(_starters[i].$1),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _saving ? null : _finish,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Começar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
