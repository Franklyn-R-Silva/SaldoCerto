// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/models/category.dart';

void main() {
  group('Category.fromMap', () {
    test('reads all fields', () {
      final c = Category.fromMap({
        'id': 'c1',
        'name': 'Food',
        'color': 0xFF112233,
        'icon': 'food',
        'monthly_limit': 500,
        'rollover_enabled': true,
      });
      expect(c.id, 'c1');
      expect(c.name, 'Food');
      expect(c.colorValue, 0xFF112233);
      expect(c.iconKey, 'food');
      expect(c.monthlyLimit, 500);
      expect(c.rolloverEnabled, isTrue);
    });

    test('applies defaults for missing color/icon/limit/rollover', () {
      final c = Category.fromMap({'id': 'c1', 'name': 'X'});
      expect(c.colorValue, 0xFF1E8E5A);
      expect(c.iconKey, 'category');
      expect(c.monthlyLimit, 0);
      expect(c.rolloverEnabled, isFalse);
      expect(c.bucket, isNull);
    });

    test('reads the 50/30/20 bucket, null when absent/unknown', () {
      expect(
        Category.fromMap({'id': 'c', 'name': 'X', 'bucket': 'needs'}).bucket,
        CategoryBucket.needs,
      );
      expect(
        Category.fromMap({'id': 'c', 'name': 'X', 'bucket': 'zzz'}).bucket,
        isNull,
      );
    });
  });

  test('toInsert carries user id, rollover and bucket', () {
    const c = Category(
        id: '',
        name: 'Food',
        colorValue: 1,
        iconKey: 'food',
        monthlyLimit: 200,
        rolloverEnabled: true,
        bucket: CategoryBucket.needs);
    final map = c.toInsert('u1');
    expect(map['user_id'], 'u1');
    expect(map['monthly_limit'], 200);
    expect(map['rollover_enabled'], isTrue);
    expect(map['bucket'], 'needs');
    expect(map.containsKey('id'), isFalse); // server generates the id
  });

  test('toUpdate sends null bucket when unclassified', () {
    const c = Category(
        id: 'c1', name: 'X', colorValue: 1, iconKey: 'food', monthlyLimit: 0);
    expect(c.toUpdate()['bucket'], isNull);
  });

  test('copyWith flips rollover without mutating the original', () {
    const c = Category(
        id: 'c1',
        name: 'Food',
        colorValue: 1,
        iconKey: 'food',
        monthlyLimit: 100);
    final updated = c.copyWith(rolloverEnabled: true, monthlyLimit: 150);
    expect(c.rolloverEnabled, isFalse);
    expect(updated.rolloverEnabled, isTrue);
    expect(updated.monthlyLimit, 150);
    expect(updated.id, 'c1');
  });
}
