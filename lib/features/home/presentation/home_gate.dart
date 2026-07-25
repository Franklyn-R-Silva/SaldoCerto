// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/session/app_context.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../auth/presentation/password_reset.dart';
import '../../company/presentation/company_shell.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../profile/data/profile_repository.dart';
import 'main_shell.dart';

/// Decides where a logged-in user lands: onboarding until a salary is set,
/// otherwise the main app shell.
class HomeGate extends ConsumerStatefulWidget {
  const HomeGate({super.key});

  @override
  ConsumerState<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends ConsumerState<HomeGate> {
  /// Guards against opening a second "new password" sheet if the recovery event
  /// fires more than once.
  bool _passwordSheetOpen = false;

  @override
  Widget build(BuildContext context) {
    // A password-recovery link opens the app → prompt for a new password.
    // Handled here (not in MainShell) so it also fires during onboarding.
    ref.listen(authStateChangesProvider, (_, next) {
      if (next.value?.event == AuthChangeEvent.passwordRecovery &&
          !_passwordSheetOpen) {
        _passwordSheetOpen = true;
        showUpdatePasswordSheet(context)
            .whenComplete(() => _passwordSheetOpen = false);
      }
    });

    // "Two apps in one": in company mode, show the company shell and bypass the
    // personal onboarding/profile gate entirely (company data is isolated).
    if (ref.watch(activeContextProvider).isCompany) {
      return const CompanyShell();
    }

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
