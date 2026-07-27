// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/locale_provider.dart';
import 'package:saldocerto/features/budget/data/category_repository.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/l10n/app_localizations.dart';
import 'package:saldocerto/l10n/l10n_resolver.dart';

/// Preset categories offered on first run. `id` is empty — filled by the DB.
/// Tuple: (iconKey, ARGB color). The display/persisted name is localized via
/// [starterCategoryName] (indexed to match this list).
const starterCategories = <(String icon, int color)>[
  ('home', 0xFF2563EB),
  ('food', 0xFF1E8E5A),
  ('transport', 0xFFE0A106),
  ('health', 0xFFD64545),
  ('entertainment', 0xFF7C3AED),
  ('bills', 0xFF0891B2),
];

/// Localized name of the starter category at [index] in [starterCategories].
String starterCategoryName(AppLocalizations l10n, int index) {
  switch (index) {
    case 0:
      return l10n.onboardingCategoryHousing;
    case 1:
      return l10n.onboardingCategoryFood;
    case 2:
      return l10n.onboardingCategoryTransport;
    case 3:
      return l10n.onboardingCategoryHealth;
    case 4:
      return l10n.onboardingCategoryLeisure;
    case 5:
      return l10n.onboardingCategoryBills;
    default:
      return '';
  }
}

/// 50/30/20 bucket for the starter category at [index] (leisure = wants, the
/// rest = needs). Savings gets its own starter category, added in [finish].
CategoryBucket starterCategoryBucket(int index) => index == 4 ? CategoryBucket.wants : CategoryBucket.needs;

final onboardingControllerProvider = AsyncNotifierProvider<OnboardingController, void>(OnboardingController.new);

/// Handles the first-run setup: persists the salary and the chosen starter
/// categories, then refreshes the profile so the router leaves onboarding.
///
/// Keeps this logic out of the widget (which only talks to controllers, never
/// repositories) and replaces the manual `_saving`/try-catch with [AsyncValue].
class OnboardingController extends AsyncNotifier<void> {
  @override
  void build() {}

  /// Saves [fullName], [salary] and the categories at [selectedIndices] (into
  /// [starterCategories]). State becomes [AsyncError] on failure so the screen
  /// can surface it; otherwise the profile is invalidated to exit onboarding.
  Future<void> finish({
    required double salary,
    required String fullName,
    required Set<int> selectedIndices,
    bool use503020 = false,
  }) async {
    state = const AsyncLoading();
    final l10n = resolveL10n(ref.read(localeProvider));
    state = await AsyncValue.guard(() async {
      final profileRepo = ref.read(profileRepositoryProvider);
      await profileRepo.updateSalary(salary, fullName: fullName);
      if (use503020) await profileRepo.setBudgetMethod('m503020');
      final chosen = selectedIndices
          .map(
            (i) => Category(
              id: '',
              name: starterCategoryName(l10n, i),
              colorValue: starterCategories[i].$2,
              iconKey: starterCategories[i].$1,
              monthlyLimit: 0,
              bucket: use503020 ? starterCategoryBucket(i) : null,
            ),
          )
          .toList();
      if (use503020) {
        // Add a Savings starter so the 20% bucket isn't empty on day one.
        chosen.add(
          Category(
            id: '',
            name: l10n.onboardingCategorySavings,
            colorValue: 0xFFDB2777, // pink — distinct from the other starters
            iconKey: 'savings',
            monthlyLimit: 0,
            bucket: CategoryBucket.savings,
          ),
        );
      }
      await ref.read(categoryRepositoryProvider).createMany(chosen);
      // Brand-new user: arm the welcome walkthrough + per-page tutorials before
      // the profile refresh drops them into the shell.
      await ref.read(tutorialControllerProvider.notifier).armTours();
      ref.invalidate(profileProvider);
    });
  }
}
