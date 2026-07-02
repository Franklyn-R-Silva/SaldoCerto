// Dart imports:
import 'dart:async';
import 'dart:io';

// Package imports:
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../logging/app_logger.dart';
import 'failure.dart';

/// Translates low-level exceptions from Supabase / networking into a [Failure]
/// carrying a pt-BR message suitable for display. Logs the root cause so we can
/// diagnose issues that the user only sees as a friendly message.
Failure mapError(Object error, [StackTrace? stackTrace]) {
  if (error is Failure) return error;

  final Failure failure;
  if (error is GoogleSignInException) {
    failure = const AuthFailure('Falha no login com Google.');
  } else if (error is AuthException) {
    failure = AuthFailure(_authMessage(error.message));
  } else if (error is PostgrestException) {
    failure = DataFailure(_postgrestMessage(error));
  } else if (error is SocketException || error is TimeoutException) {
    failure = const NetworkFailure();
  } else {
    failure = const UnknownFailure();
  }

  log.e('${failure.runtimeType}: ${failure.message}',
      error: error, stackTrace: stackTrace);
  return failure;
}

String _authMessage(String raw) {
  final lower = raw.toLowerCase();
  if (lower.contains('invalid login')) {
    return 'E-mail ou senha inválidos.';
  }
  if (lower.contains('already registered') ||
      lower.contains('already been registered')) {
    return 'Este e-mail já está cadastrado.';
  }
  if (lower.contains('password') && lower.contains('6')) {
    return 'A senha deve ter no mínimo 6 caracteres.';
  }
  if (lower.contains('email not confirmed')) {
    return 'Confirme seu e-mail antes de entrar.';
  }
  return raw;
}

String _postgrestMessage(PostgrestException error) {
  final code = error.code;
  final lower = error.message.toLowerCase();

  if (code == '23505' || lower.contains('duplicate key')) {
    return 'Este registro já existe ou está em conflito.';
  }
  if (code == '23502' || lower.contains('null value in column')) {
    return 'Por favor, preencha todos os campos obrigatórios.';
  }
  if (code == '23503' || lower.contains('foreign key constraint')) {
    return 'Não foi possível concluir a operação devido a uma dependência de dados.';
  }
  if (code == '42501' || lower.contains('row-level security policy') || lower.contains('permission denied')) {
    return 'Você não tem permissão para realizar esta operação.';
  }
  if (code == 'PGRST116' || lower.contains('contains 0 rows')) {
    return 'O registro solicitado não foi encontrado.';
  }
  if (lower.contains('jwt expired') || lower.contains('invalid jwt')) {
    return 'Sua sessão expirou. Por favor, faça login novamente.';
  }

  return 'Ocorreu um erro ao processar os dados. Tente novamente mais tarde.';
}
