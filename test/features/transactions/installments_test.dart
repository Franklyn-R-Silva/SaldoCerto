// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';

void main() {
  group('splitInstallmentAmounts', () {
    test('parcels sum back to the total (exact cents)', () {
      final parts = TransactionRepository.splitInstallmentAmounts(100, 3);
      expect(parts.length, 3);
      final totalCents =
          parts.fold<int>(0, (s, v) => s + (v * 100).round());
      expect(totalCents, 10000); // R$ 100,00
    });

    test('spreads the remainder over the first parcels', () {
      final parts = TransactionRepository.splitInstallmentAmounts(100, 3);
      expect(parts[0], closeTo(33.34, 1e-9));
      expect(parts[1], closeTo(33.33, 1e-9));
      expect(parts[2], closeTo(33.33, 1e-9));
    });

    test('even split has equal parcels', () {
      expect(TransactionRepository.splitInstallmentAmounts(90, 3),
          [30.0, 30.0, 30.0]);
    });
  });

  group('installmentDate clamps the day to the target month length', () {
    test('Jan 31 + 1 month -> Feb 28 (non-leap 2026)', () {
      expect(TransactionRepository.installmentDate(DateTime(2026, 1, 31), 1),
          DateTime(2026, 2, 28));
    });

    test('Jan 31 + 1 month -> Feb 29 (leap 2028)', () {
      expect(TransactionRepository.installmentDate(DateTime(2028, 1, 31), 1),
          DateTime(2028, 2, 29));
    });

    test('keeps the day when it fits the month', () {
      expect(TransactionRepository.installmentDate(DateTime(2026, 1, 15), 2),
          DateTime(2026, 3, 15));
    });

    test('wraps the year across December', () {
      expect(TransactionRepository.installmentDate(DateTime(2026, 12, 10), 1),
          DateTime(2027, 1, 10));
    });
  });
}
