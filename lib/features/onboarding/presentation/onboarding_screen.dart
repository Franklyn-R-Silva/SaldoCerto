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
import '../../../core/widgets/money_field.dart';
import '../../budget/domain/category_icons.dart';
import 'onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _salary = TextEditingController();
  final _selected = <int>{0, 1, 2}; // first three pre-checked

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  void _finish() {
    if (!_formKey.currentState!.validate()) return;
    final salary = Formatters.parseAmount(_salary.text)!;
    // Fire-and-forget: the controller owns the loading/error state, surfaced via
    // ref.watch (button spinner) and ref.listen (error snackbar) in build().
    ref.read(onboardingControllerProvider.notifier).finish(
          salary: salary,
          selectedIndices: _selected,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final onboardingState = ref.watch(onboardingControllerProvider);
    final saving = onboardingState.isLoading;

    ref.listen(onboardingControllerProvider, (_, next) {
      if (next.hasError) {
        showErrorSnackBar(context, localizeError(context, next.error!));
      }
    });

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primary.withValues(alpha: 0.12),
              scheme.surface,
              scheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const StaggeredItem(
                        index: 0,
                        child: Center(
                          child: _OnboardingHeroIcon(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      StaggeredItem(
                        index: 1,
                        child: Text(
                          l10n.onboardingTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      StaggeredItem(
                        index: 2,
                        child: Text(
                          l10n.onboardingSubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      StaggeredItem(
                        index: 3,
                        child: MoneyField(
                          controller: _salary,
                          label: l10n.onboardingSalaryLabel,
                          autofocus: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      StaggeredItem(
                        index: 4,
                        child: Text(
                          l10n.onboardingCategoriesTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      StaggeredItem(
                        index: 5,
                        child: Text(
                          l10n.onboardingCategoriesHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      StaggeredItem(
                        index: 6,
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (var i = 0; i < starterCategories.length; i++)
                              AnimatedPressCard(
                                pressedScale: 0.93,
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => setState(() {
                                  if (_selected.contains(i)) {
                                    _selected.remove(i);
                                  } else {
                                    _selected.add(i);
                                  }
                                }),
                                child: FilterChip(
                                  selected: _selected.contains(i),
                                  onSelected: (on) => setState(() {
                                    on ? _selected.add(i) : _selected.remove(i);
                                  }),
                                  avatar: Icon(
                                    CategoryIcons.resolve(starterCategories[i].$1),
                                    color: Color(starterCategories[i].$2),
                                    size: 18,
                                  ),
                                  label: Text(
                                    starterCategoryName(l10n, i),
                                    style: TextStyle(
                                      fontWeight: _selected.contains(i)
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      StaggeredItem(
                        index: 7,
                        child: AnimatedPressCard(
                          onTap: saving ? null : _finish,
                          borderRadius: BorderRadius.circular(16),
                          child: FilledButton(
                            onPressed: saving ? null : _finish,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: saving
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(l10n.onboardingFinishButton),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeroIcon extends StatelessWidget {
  const _OnboardingHeroIcon();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            scheme.primary.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(
        Icons.rocket_launch_rounded,
        color: scheme.onPrimary,
        size: 38,
      ),
    );
  }
}
