// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/config/env.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/error/failure.dart';
import '../../../core/supabase/supabase_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

/// Wraps Supabase auth. Throws a [Failure] (via [mapError]) on any error so the
/// controller/UI can show a pt-BR message.
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  bool _googleInitialized = false;

  User? get currentUser => _client.auth.currentUser;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Google sign-in.
  ///
  /// - **Web:** Supabase OAuth (redirects back to the current origin).
  /// - **Mobile:** native Google account picker (no browser) via `google_sign_in`,
  ///   exchanging the Google ID token with Supabase through `signInWithIdToken`.
  ///   Requires the Google provider enabled in Supabase with the Web client
  ///   credentials, an Android OAuth client with the app SHA-1, and
  ///   "Skip nonce checks" enabled. See README.
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      try {
        await _client.auth.signInWithOAuth(OAuthProvider.google);
      } catch (e) {
        throw mapError(e);
      }
      return;
    }

    try {
      final googleSignIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await googleSignIn.initialize(serverClientId: Env.googleWebClientId);
        _googleInitialized = true;
      }

      final account = await googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure('Não foi possível obter o token do Google.');
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
    } on GoogleSignInException catch (e) {
      // User dismissed the native sheet — not an error, just abort quietly.
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      throw mapError(e);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Sends a password-reset email. The link returns to the app (deep link on
  /// mobile, current origin on web) and triggers a passwordRecovery session.
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? null : 'com.franklyn.saldocerto://login-callback',
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Sets a new password for the current (recovery or signed-in) user.
  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw mapError(e);
    }
  }
}
