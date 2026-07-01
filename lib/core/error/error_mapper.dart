import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'failure.dart';

/// Translates low-level exceptions from Supabase / networking into a [Failure]
/// carrying a pt-BR message suitable for display.
Failure mapError(Object error) {
  if (error is Failure) return error;
  if (error is AuthException) {
    return AuthFailure(_authMessage(error.message));
  }
  if (error is PostgrestException) {
    return DataFailure(error.message);
  }
  if (error is SocketException || error is TimeoutException) {
    return const NetworkFailure();
  }
  return const UnknownFailure();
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
