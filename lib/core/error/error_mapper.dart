// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../l10n/app_localizations.dart';
import '../logging/app_logger.dart';
import 'failure.dart';

/// Translates low-level exceptions from Supabase / networking into a [Failure]
/// carrying a stable [FailureCode] (and a pt-BR fallback message). Logs the root
/// cause so we can diagnose issues that the user only sees as a friendly message.
///
/// Display the *localized* text with [localizeError] / [localizeFailure]; the
/// embedded [Failure.message] is only a fallback (and used for `FailureCode.raw`).
Failure mapError(Object error, [StackTrace? stackTrace]) {
  if (error is Failure) return error;

  final Failure failure;
  if (error is GoogleSignInException) {
    failure = const AuthFailure('Falha no login com Google.', FailureCode.authGoogle);
  } else if (error is AuthException) {
    final (code, message) = _authError(error.message);
    failure = AuthFailure(message, code);
  } else if (error is PostgrestException) {
    final (code, message) = _postgrestError(error);
    failure = DataFailure(message, code);
  } else if (error is SocketException || error is TimeoutException) {
    failure = const NetworkFailure();
  } else {
    failure = const UnknownFailure();
  }

  log.e('${failure.runtimeType}: ${failure.message}',
      error: error, stackTrace: stackTrace);
  return failure;
}

(FailureCode, String) _authError(String raw) {
  final lower = raw.toLowerCase();
  if (lower.contains('invalid login')) {
    return (FailureCode.authInvalidLogin, 'E-mail ou senha inválidos.');
  }
  if (lower.contains('already registered') ||
      lower.contains('already been registered')) {
    return (FailureCode.authAlreadyRegistered, 'Este e-mail já está cadastrado.');
  }
  if (lower.contains('password') && lower.contains('6')) {
    return (FailureCode.authWeakPassword, 'A senha deve ter no mínimo 6 caracteres.');
  }
  if (lower.contains('email not confirmed')) {
    return (FailureCode.authEmailNotConfirmed, 'Confirme seu e-mail antes de entrar.');
  }
  // Unmapped backend message: pass it through verbatim (not translatable).
  return (FailureCode.raw, raw);
}

(FailureCode, String) _postgrestError(PostgrestException error) {
  final code = error.code;
  final lower = error.message.toLowerCase();

  if (code == '23505' || lower.contains('duplicate key')) {
    return (FailureCode.dataDuplicate, 'Este registro já existe ou está em conflito.');
  }
  if (code == '23502' || lower.contains('null value in column')) {
    return (
      FailureCode.dataMissingField,
      'Por favor, preencha todos os campos obrigatórios.',
    );
  }
  if (code == '23503' || lower.contains('foreign key constraint')) {
    return (
      FailureCode.dataForeignKey,
      'Não foi possível concluir a operação devido a uma dependência de dados.',
    );
  }
  if (code == '42501' ||
      lower.contains('row-level security policy') ||
      lower.contains('permission denied')) {
    return (
      FailureCode.dataPermission,
      'Você não tem permissão para realizar esta operação.',
    );
  }
  if (code == 'PGRST116' || lower.contains('contains 0 rows')) {
    return (FailureCode.dataNotFound, 'O registro solicitado não foi encontrado.');
  }
  if (lower.contains('jwt expired') || lower.contains('invalid jwt')) {
    return (
      FailureCode.dataSessionExpired,
      'Sua sessão expirou. Por favor, faça login novamente.',
    );
  }

  return (
    FailureCode.dataGeneric,
    'Ocorreu um erro ao processar os dados. Tente novamente mais tarde.',
  );
}

/// Maps any [error] to a localized, user-facing message. Convenience wrapper
/// around `mapError` + [localizeFailure] used at display sites (snackbars, views).
String localizeError(BuildContext context, Object error) =>
    localizeFailure(AppLocalizations.of(context), mapError(error));

/// Resolves a [Failure]'s stable [FailureCode] to a localized string.
String localizeFailure(AppLocalizations l10n, Failure f) {
  switch (f.code) {
    case FailureCode.authGeneric:
      return l10n.errAuthGeneric;
    case FailureCode.authGoogle:
      return l10n.errAuthGoogle;
    case FailureCode.authGoogleToken:
      return l10n.errAuthGoogleToken;
    case FailureCode.authInvalidLogin:
      return l10n.errAuthInvalidLogin;
    case FailureCode.authAlreadyRegistered:
      return l10n.errAuthAlreadyRegistered;
    case FailureCode.authWeakPassword:
      return l10n.errAuthWeakPassword;
    case FailureCode.authEmailNotConfirmed:
      return l10n.errAuthEmailNotConfirmed;
    case FailureCode.authSessionExpired:
      return l10n.errAuthSessionExpired;
    case FailureCode.network:
      return l10n.errNetwork;
    case FailureCode.dataGeneric:
      return l10n.errDataGeneric;
    case FailureCode.dataDuplicate:
      return l10n.errDataDuplicate;
    case FailureCode.dataMissingField:
      return l10n.errDataMissingField;
    case FailureCode.dataForeignKey:
      return l10n.errDataForeignKey;
    case FailureCode.dataPermission:
      return l10n.errDataPermission;
    case FailureCode.dataNotFound:
      return l10n.errDataNotFound;
    case FailureCode.dataSessionExpired:
      return l10n.errDataSessionExpired;
    case FailureCode.unknown:
      return l10n.errUnknown;
    case FailureCode.raw:
      return f.message;
  }
}
