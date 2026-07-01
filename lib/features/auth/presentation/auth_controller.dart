// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../data/auth_repository.dart';

/// Drives the auth forms. State is `AsyncValue<void>`:
/// - `data`   → idle / success
/// - `loading` → request in flight (disable buttons)
/// - `error`  → show the message near the form
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> signIn(String email, String password) =>
      _run(() => _repo.signInWithEmail(email: email, password: password));

  Future<bool> signUp(String email, String password, String fullName) =>
      _run(() => _repo.signUpWithEmail(
            email: email,
            password: password,
            fullName: fullName,
          ));

  Future<bool> signInWithGoogle() => _run(_repo.signInWithGoogle);

  Future<bool> resetPassword(String email) =>
      _run(() => _repo.resetPassword(email));

  Future<bool> updatePassword(String newPassword) =>
      _run(() => _repo.updatePassword(newPassword));

  Future<void> signOut() => _run(_repo.signOut);

  /// Runs [action], reflecting loading/error in [state]. Returns whether it
  /// succeeded so screens can navigate only on success.
  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }
}
