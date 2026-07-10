// Dart imports:
import 'dart:async';
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/error/failure.dart';

void main() {
  group('mapError', () {
    test('passes an existing Failure through untouched', () {
      const original = DataFailure('erro específico');
      expect(mapError(original), same(original));
    });

    test('AuthException maps to AuthFailure with a friendly pt-BR message', () {
      final f = mapError(const AuthException('Invalid login credentials'));
      expect(f, isA<AuthFailure>());
      expect(f.message, 'E-mail ou senha inválidos.');
    });

    test('AuthException for an existing e-mail is translated', () {
      final f = mapError(const AuthException('User already registered'));
      expect(f, isA<AuthFailure>());
      expect(f.message, 'Este e-mail já está cadastrado.');
    });

    test('unknown AuthException keeps its raw message', () {
      final f = mapError(const AuthException('Some unmapped auth error'));
      expect(f, isA<AuthFailure>());
      expect(f.message, 'Some unmapped auth error');
    });

    test('PostgrestException duplicate key maps to a conflict message', () {
      final f = mapError(
          const PostgrestException(message: 'duplicate key', code: '23505'));
      expect(f, isA<DataFailure>());
      expect(f.message, 'Este registro já existe ou está em conflito.');
    });

    test('PostgrestException RLS violation maps to a permission message', () {
      final f = mapError(const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501'));
      expect(f, isA<DataFailure>());
      expect(f.message, 'Você não tem permissão para realizar esta operação.');
    });

    test('unmapped PostgrestException falls back to a generic data message', () {
      final f = mapError(
          const PostgrestException(message: 'something weird', code: 'XXYYZ'));
      expect(f, isA<DataFailure>());
      expect(f.message,
          'Ocorreu um erro ao processar os dados. Tente novamente mais tarde.');
    });

    test('SocketException maps to NetworkFailure', () {
      expect(mapError(const SocketException('no route')), isA<NetworkFailure>());
    });

    test('TimeoutException maps to NetworkFailure', () {
      expect(mapError(TimeoutException('slow')), isA<NetworkFailure>());
    });

    test('anything else maps to UnknownFailure', () {
      expect(mapError(Exception('boom')), isA<UnknownFailure>());
      expect(mapError('a string'), isA<UnknownFailure>());
    });
  });
}
