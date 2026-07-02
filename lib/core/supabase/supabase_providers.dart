// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../error/failure.dart';

/// The shared Supabase client. `Supabase.initialize` runs once in `main()`.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// The current user's id, or a handled [AuthFailure] if signed out (instead of
/// an unmapped null-check crash during sign-out/session expiry).
String requireUserId(SupabaseClient client) {
  final user = client.auth.currentUser;
  if (user == null) {
    throw const AuthFailure(
        'Sessão expirada. Entre novamente.', FailureCode.authSessionExpired);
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
