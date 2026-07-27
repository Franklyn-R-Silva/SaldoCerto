// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/session/app_context.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/core/widgets/async_value_view.dart';
import 'package:saldocerto/features/auth/presentation/widgets/password_reset.dart';
import 'package:saldocerto/features/company/presentation/screens/company_shell.dart';
import 'package:saldocerto/features/home/presentation/screens/main_shell.dart';
import 'package:saldocerto/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';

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
      if (next.value?.event == AuthChangeEvent.passwordRecovery && !_passwordSheetOpen) {
        _passwordSheetOpen = true;
        showUpdatePasswordSheet(context).whenComplete(() => _passwordSheetOpen = false);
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
        data: (p) => p.hasSalary ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }
}
