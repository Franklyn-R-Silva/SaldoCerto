// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/auth/presentation/screens/login_screen.dart';
import 'package:saldocerto/features/auth/presentation/screens/signup_screen.dart';
import 'package:saldocerto/features/home/presentation/screens/home_gate.dart';

class AppRoutes {
  const AppRoutes._();
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/';
}

/// App router. Guards everything behind auth; the [HomeGate] then decides
/// between onboarding and the main shell based on the user's profile.
final routerProvider = Provider<GoRouter>((ref) {
  // Bump a listenable whenever auth changes so go_router re-evaluates redirect.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authStateChangesProvider, (_, _) => refresh.value++);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = ref.read(supabaseClientProvider).auth.currentUser != null;
      final loc = state.matchedLocation;
      final onAuthPage = loc == AppRoutes.login || loc == AppRoutes.signup;

      if (!loggedIn) return onAuthPage ? null : AppRoutes.login;
      if (onAuthPage) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup, builder: (context, state) => const SignupScreen()),
      GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeGate()),
    ],
  );
});
