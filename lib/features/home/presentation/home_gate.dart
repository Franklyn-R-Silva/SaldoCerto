// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/widgets/async_value_view.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../profile/data/profile_repository.dart';
import 'main_shell.dart';

/// Decides where a logged-in user lands: onboarding until a salary is set,
/// otherwise the main app shell.
class HomeGate extends ConsumerWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Scaffold(
      body: AsyncValueView(
        value: profile,
        onRetry: () => ref.invalidate(profileProvider),
        data: (p) =>
            p.hasSalary ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }
}
