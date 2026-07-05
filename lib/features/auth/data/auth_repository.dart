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
import '../../../core/logging/app_logger.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Deep link that auth e-mails (sign-up confirmation, password recovery)
/// redirect back to on mobile. Must match the intent-filter in
/// `AndroidManifest.xml` and the Redirect URLs allow-list in Supabase. On web
/// the redirect is the current origin, so this is only used off-web.
const _authDeepLink = 'com.franklyn.saldocerto://login-callback';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

/// Whether the signed-in user has an email/password identity, so offering to
/// change the password makes sense. Users who signed in only with Google have
/// no app-managed password, so this is `false` for them.
final canChangePasswordProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return false;
  final identities = user.identities;
  if (identities != null && identities.isNotEmpty) {
    return identities.any((i) => i.provider == 'email');
  }
  // Fallback when identities aren't populated on the session object.
  return user.appMetadata['provider'] == 'email';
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
        // The confirmation e-mail deep-links back into the app (mobile), which
        // completes the session so the user lands signed in — no need to return
        // to the app and log in manually.
        emailRedirectTo: kIsWeb ? null : _authDeepLink,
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
        log.i('[GoogleSignIn] Iniciando login no Web via Supabase OAuth...');
        await _client.auth.signInWithOAuth(OAuthProvider.google);
      } catch (e, st) {
        log.e('[GoogleSignIn] Erro no login Google (Web): $e', error: e, stackTrace: st);
        throw mapError(e, st);
      }
      return;
    }

    try {
      log.i('[GoogleSignIn] Iniciando login no Mobile. GOOGLE_WEB_CLIENT_ID=${Env.googleWebClientId}');
      final googleSignIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        log.d('[GoogleSignIn] Inicializando GoogleSignIn com serverClientId...');
        await googleSignIn.initialize(serverClientId: Env.googleWebClientId);
        _googleInitialized = true;
      }

      log.i('[GoogleSignIn] Chamando googleSignIn.authenticate()...');
      final account = await googleSignIn.authenticate();
      log.i('[GoogleSignIn] Conta Google selecionada: ${account.email}. Obtendo tokens...');
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        log.e('[GoogleSignIn] Token ID retornou nulo! Verifique se o GOOGLE_WEB_CLIENT_ID configurado no .env é do tipo "Cliente Web" (não Android) no Google Cloud Console.');
        throw const AuthFailure(
            'Não foi possível obter o token do Google.',
            FailureCode.authGoogleToken);
      }

      log.i('[GoogleSignIn] Token ID obtido com sucesso. Autenticando no Supabase (signInWithIdToken)...');
      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
      log.i('[GoogleSignIn] Autenticado com sucesso no Supabase via Google!');
    } on GoogleSignInException catch (e, st) {
      log.w('[GoogleSignIn] GoogleSignInException gerada: code=${e.code}, description=${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        log.i('[GoogleSignIn] Fluxo cancelado pelo usuário.');
        return;
      }
      log.e('[GoogleSignIn] Falha na exceção do Google: ${e.code} / ${e.description}', error: e, stackTrace: st);
      throw mapError(e, st);
    } catch (e, st) {
      log.e('[GoogleSignIn] Erro inesperado ao tentar logar com Google: $e', error: e, stackTrace: st);
      throw mapError(e, st);
    }
  }

  /// Sends a password-reset email. The link returns to the app (deep link on
  /// mobile, current origin on web) and triggers a passwordRecovery session.
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? null : _authDeepLink,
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

  /// Permanently deletes the signed-in user and all their data.
  ///
  /// Calls the `delete_user` Postgres RPC (SECURITY DEFINER — see
  /// `supabase/migrations/0005_delete_account.sql`), which removes the row from
  /// `auth.users`; every user table cascades from it, so all data is erased.
  /// Signs out afterwards so the router redirects back to login.
  Future<void> deleteAccount() async {
    try {
      await _client.rpc<void>('delete_user');
      await _client.auth.signOut();
    } catch (e) {
      throw mapError(e);
    }
  }
}
