// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/offline/offline_sort.dart';

void main() {
  Map<String, dynamic> row(Map<String, dynamic> m) => m;

  group('byCreatedAtAsc', () {
    test('orders oldest first', () {
      final list = [
        row({'created_at': '2026-03-01'}),
        row({'created_at': '2026-01-01'}),
        row({'created_at': '2026-02-01'}),
      ]..sort(byCreatedAtAsc);
      expect(list.map((r) => r['created_at']),
          ['2026-01-01', '2026-02-01', '2026-03-01']);
    });

    test('rows without created_at (locally inserted) sort last', () {
      final list = [
        row({'id': 'local'}),
        row({'created_at': '2026-01-01'}),
      ]..sort(byCreatedAtAsc);
      expect(list.first['created_at'], '2026-01-01');
      expect(list.last['id'], 'local');
    });
  });

  group('byDueDayAsc', () {
    test('orders by numeric due day', () {
      final list = [
        row({'due_day': 20}),
        row({'due_day': 5}),
        row({'due_day': 12}),
      ]..sort(byDueDayAsc);
      expect(list.map((r) => r['due_day']), [5, 12, 20]);
    });
  });

  group('byOccurredThenCreatedDesc', () {
    test('newest occurred_on first, ties broken by created_at desc', () {
      final list = [
        row({'occurred_on': '2026-01-10', 'created_at': '2026-01-10T08:00'}),
        row({'occurred_on': '2026-01-10', 'created_at': '2026-01-10T09:00'}),
        row({'occurred_on': '2026-01-11', 'created_at': '2026-01-11T07:00'}),
      ]..sort(byOccurredThenCreatedDesc);
      expect(list[0]['occurred_on'], '2026-01-11');
      // Same day: later created_at comes first.
      expect(list[1]['created_at'], '2026-01-10T09:00');
      expect(list[2]['created_at'], '2026-01-10T08:00');
    });
  });

  group('byOccurredAsc', () {
    test('orders oldest occurred_on first', () {
      final list = [
        row({'occurred_on': '2026-02-01'}),
        row({'occurred_on': '2026-01-15'}),
      ]..sort(byOccurredAsc);
      expect(list.first['occurred_on'], '2026-01-15');
    });
  });
}
