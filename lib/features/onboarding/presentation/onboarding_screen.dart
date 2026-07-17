// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/money_field.dart';
import '../../budget/domain/category_icons.dart';
import '../../profile/data/profile_repository.dart';
import 'onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _salary = TextEditingController();
  final _selected = <int>{0, 1, 2}; // first three pre-checked
  final _pageController = PageController();
  int _page = 0;
  bool _namePrefilled = false;
  bool _use503020 = false;

  static const _pageDuration = Duration(milliseconds: 320);

  @override
  void dispose() {
    _name.dispose();
    _salary.dispose();
    _pageController.dispose();
    super.dispose();
  }

  /// Step 1 → 2: only advance once the salary form is valid.
  void _next() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _pageController.nextPage(duration: _pageDuration, curve: Curves.easeInOut);
  }

  void _back() {
    _pageController.previousPage(
        duration: _pageDuration, curve: Curves.easeInOut);
  }

  void _finish() {
    // Name + salary were already validated before leaving step 1.
    final salary = Formatters.parseAmount(_salary.text)!;
    // Fire-and-forget: the controller owns the loading/error state, surfaced via
    // ref.watch (button spinner) and ref.listen (error snackbar) in build().
    ref.read(onboardingControllerProvider.notifier).finish(
          salary: salary,
          fullName: _name.text.trim(),
          selectedIndices: _selected,
          use503020: _use503020,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final onboardingState = ref.watch(onboardingControllerProvider);
    final saving = onboardingState.isLoading;

    // Prefill the name once from the profile (set at sign-up or by Google), so
    // the user only confirms it. Still required — guarantees a name is captured
    // on first run regardless of how they signed in.
    if (!_namePrefilled) {
      final existing = ref.read(profileProvider).asData?.value.fullName ?? '';
      if (existing.isNotEmpty) _name.text = existing;
      _namePrefilled = true;
    }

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
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              _StepDots(count: 2, active: _page),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  // Advance/return is driven by the buttons so step 1's form is
                  // always validated before reaching the notifications step.
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _profileStep(theme, scheme, l10n),
                    _notificationsStep(theme, scheme, l10n, saving),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Step 1 — salary + starter categories (the original onboarding content).
  Widget _profileStep(ThemeData theme, ColorScheme scheme, AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            // Surface field errors as the user types, not only on "Next".
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StaggeredItem(
                  index: 0,
                  child: Center(child: _OnboardingHeroIcon()),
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
                const SizedBox(height: 10),
                // The repositioning promise, said with pride: manual entry is a
                // privacy feature, not a limitation — we never ask for the bank.
                StaggeredItem(
                  index: 2,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 15, color: scheme.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.onboardingPrivacyNote,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                StaggeredItem(
                  index: 3,
                  child: TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l10n.authNameLabel),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.authNameRequired
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredItem(
                  index: 4,
                  child: MoneyField(
                    controller: _salary,
                    label: l10n.onboardingSalaryLabel,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                StaggeredItem(
                  index: 5,
                  child: Text(
                    l10n.onboardingCategoriesTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                StaggeredItem(
                  index: 6,
                  child: Text(
                    l10n.onboardingCategoriesHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredItem(
                  index: 7,
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var i = 0; i < starterCategories.length; i++)
                        AnimatedPressCard(
                          pressedScale: 0.93,
                          borderRadius: BorderRadius.circular(AppRadii.xl),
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
                const SizedBox(height: AppSpacing.lg),
                StaggeredItem(
                  index: 8,
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.lg)),
                    child: SwitchListTile(
                      value: _use503020,
                      onChanged: (v) => setState(() => _use503020 = v),
                      title: Text(l10n.onboarding503020Toggle,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.onboarding503020Desc),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg)),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                StaggeredItem(
                  index: 9,
                  child: AnimatedPressCard(
                    onTap: _next,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    child: FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                      ),
                      child: Text(l10n.onboardingNext),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Step 2 — opt into reminders and pick the times. Talks to the notification
  /// controller directly (device-local prefs), mirroring the settings screen.
  Widget _notificationsStep(
    ThemeData theme,
    ColorScheme scheme,
    AppLocalizations l10n,
    bool saving,
  ) {
    final notifPrefs = ref.watch(notificationPreferencesProvider);
    final notifController = ref.read(notificationPreferencesProvider.notifier);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StaggeredItem(
                index: 0,
                child: Center(
                  child: _OnboardingHeroIcon(
                    icon: Icons.notifications_active_rounded,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              StaggeredItem(
                index: 1,
                child: Text(
                  l10n.onboardingNotifTitle,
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
                  l10n.onboardingNotifSubtitle,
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
                child: AnimatedPressCard(
                  borderRadius: BorderRadius.circular(18),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: notifPrefs.enabled,
                          title: Text(l10n.onboardingNotifEnable,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(l10n.settingsNotifEnableDesc),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)),
                          onChanged: (value) async {
                            final ok =
                                await notifController.setMasterEnabled(value);
                            if (!ok && mounted) {
                              showErrorSnackBar(
                                  context, l10n.settingsNotifPermissionDenied);
                            }
                          },
                        ),
                        if (notifPrefs.enabled) ...[
                          const Divider(height: 1),
                          ListTile(
                            title: Text(l10n.settingsBillsTime,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(l10n.settingsBillsTimeDesc),
                            trailing: _timePill(
                              scheme.primary,
                              notifPrefs.reminderTime.format(context),
                            ),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: notifPrefs.reminderTime,
                              );
                              if (picked != null) {
                                await notifController.setReminderTime(picked);
                              }
                            },
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            value: notifPrefs.dailySummaryEnabled,
                            title: Text(l10n.settingsDailyReminder,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(l10n.settingsDailyReminderDesc),
                            onChanged: (val) {
                              notifController.setDailySummary(enabled: val);
                            },
                          ),
                          if (notifPrefs.dailySummaryEnabled)
                            ListTile(
                              title: Text(l10n.settingsDailyReminderTime,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              trailing: _timePill(
                                scheme.tertiary,
                                notifPrefs.dailySummaryTime.format(context),
                              ),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: notifPrefs.dailySummaryTime,
                                );
                                if (picked != null) {
                                  await notifController.setDailySummary(
                                      time: picked);
                                }
                              },
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredItem(
                index: 4,
                child: AnimatedPressCard(
                  onTap: saving ? null : _finish,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: FilledButton(
                    onPressed: saving ? null : _finish,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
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
              const SizedBox(height: AppSpacing.sm),
              StaggeredItem(
                index: 5,
                child: TextButton(
                  onPressed: saving ? null : _back,
                  child: Text(l10n.onboardingBack),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timePill(Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    );
  }
}

/// The two-dot page indicator at the top of the onboarding flow.
class _StepDots extends StatelessWidget {
  const _StepDots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: AppMotion.base,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == active
                  ? scheme.primary
                  : scheme.primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _OnboardingHeroIcon extends StatelessWidget {
  const _OnboardingHeroIcon({this.icon = Icons.rocket_launch_rounded});

  final IconData icon;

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
        icon,
        color: scheme.onPrimary,
        size: 38,
      ),
    );
  }
}
