// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../budget/data/category_repository.dart';
import '../../budget/domain/category.dart';
import '../../profile/data/profile_repository.dart';

/// Preset categories offered on first run. `id` is empty — filled by the DB.
/// Tuple: (name, iconKey, ARGB color).
const starterCategories = <(String name, String icon, int color)>[
  ('Moradia', 'home', 0xFF2563EB),
  ('Alimentação', 'food', 0xFF1E8E5A),
  ('Transporte', 'transport', 0xFFE0A106),
  ('Saúde', 'health', 0xFFD64545),
  ('Lazer', 'entertainment', 0xFF7C3AED),
  ('Contas', 'bills', 0xFF0891B2),
];

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, void>(OnboardingController.new);

/// Handles the first-run setup: persists the salary and the chosen starter
/// categories, then refreshes the profile so the router leaves onboarding.
///
/// Keeps this logic out of the widget (which only talks to controllers, never
/// repositories) and replaces the manual `_saving`/try-catch with [AsyncValue].
class OnboardingController extends AsyncNotifier<void> {
  @override
  void build() {}

  /// Saves [salary] and the categories at [selectedIndices] (into
  /// [starterCategories]). State becomes [AsyncError] on failure so the screen
  /// can surface it; otherwise the profile is invalidated to exit onboarding.
  Future<void> finish({
    required double salary,
    required Set<int> selectedIndices,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(profileRepositoryProvider).updateSalary(salary);
      final chosen = selectedIndices
          .map((i) => starterCategories[i])
          .map((s) => Category(
                id: '',
                name: s.$1,
                colorValue: s.$3,
                iconKey: s.$2,
                monthlyLimit: 0,
              ))
          .toList();
      await ref.read(categoryRepositoryProvider).createMany(chosen);
      ref.invalidate(profileProvider);
    });
  }
}
