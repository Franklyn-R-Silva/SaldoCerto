// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/failure.dart';

/// The shared Supabase client. `Supabase.initialize` runs once in `main()`.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// The current user's id, or a handled [AuthFailure] if signed out (instead of
/// an unmapped null-check crash during sign-out/session expiry).
String requireUserId(SupabaseClient client) {
  final user = client.auth.currentUser;
  if (user == null) {
    throw const AuthFailure('Sessão expirada. Entre novamente.', FailureCode.authSessionExpired);
  }
  return user.id;
}

/// Emits an [AuthState] every time the auth session changes
/// (sign-in, sign-out, token refresh).
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});

/// The current signed-in user, or null. Recomputed on every auth change.
final currentUserProvider = Provider<User?>((ref) {
  // Depend on the stream so this re-evaluates on sign-in/out.
  ref.watch(authStateChangesProvider);
  return ref.watch(supabaseClientProvider).auth.currentUser;
});

/// The current signed-in user's id, or null. Data controllers watch this in
/// their `build()` so they refetch when the account changes (login/logout) and
/// never serve the previous user's cached rows — otherwise, after a sign-out
/// (which wipes the local mirror) + sign-in, the in-memory providers would keep
/// stale data or show nothing until a manual refresh.
final authUserIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.id;
});
