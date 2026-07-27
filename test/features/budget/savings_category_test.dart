// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/data/category_repository.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';

Category _cat({
  required String id,
  String icon = 'category',
  CategoryBucket? bucket,
}) =>
    Category(
      id: id,
      name: id,
      colorValue: 0xFF000000,
      iconKey: icon,
      monthlyLimit: 0,
      bucket: bucket,
    );

void main() {
  test('finds the dedicated savings category (savings icon + bucket)', () {
    final cats = [
      _cat(id: 'a', icon: 'food', bucket: CategoryBucket.needs),
      _cat(id: 'b', icon: 'savings', bucket: CategoryBucket.savings),
    ];
    expect(findSavingsCategory(cats)?.id, 'b');
  });

  test('ignores a savings-icon category that is not bucketed as savings', () {
    // A user could pick the piggy-bank icon for a "wants" category; that must
    // not be treated as the deposit target.
    final cats = [_cat(id: 'a', icon: 'savings', bucket: CategoryBucket.wants)];
    expect(findSavingsCategory(cats), isNull);
  });

  test('returns null when there is no savings category', () {
    final cats = [_cat(id: 'a', icon: 'food', bucket: CategoryBucket.needs)];
    expect(findSavingsCategory(cats), isNull);
  });
}
