// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/month_range.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/transaction.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(supabaseClientProvider));
});

class TransactionRepository {
  TransactionRepository(this._client);

  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  /// Transactions within [range], newest first.
  Future<List<Tx>> fetchForMonth(MonthRange range) async {
    try {
      final rows = await _client
          .from('transactions')
          .select()
          .eq('user_id', _uid)
          .gte('occurred_on', range.startIso)
          .lt('occurred_on', range.endIso)
          .order('occurred_on', ascending: false)
          .order('created_at', ascending: false);
      return rows.map(Tx.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Fetches up to [limit] most recent transactions across all months for search.
  Future<List<Tx>> fetchAll({int limit = 250}) async {
    try {
      final rows = await _client
          .from('transactions')
          .select()
          .eq('user_id', _uid)
          .order('occurred_on', ascending: false)
          .order('created_at', ascending: false)
          .limit(limit);
      return rows.map(Tx.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Transactions with `occurred_on` in [startInclusive, endExclusive),
  /// oldest first — for reports over several months.
  Future<List<Tx>> fetchBetween(
      DateTime startInclusive, DateTime endExclusive) async {
    String iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    try {
      final rows = await _client
          .from('transactions')
          .select()
          .eq('user_id', _uid)
          .gte('occurred_on', iso(startInclusive))
          .lt('occurred_on', iso(endExclusive))
          .order('occurred_on');
      return rows.map(Tx.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> add({
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    TxType type = TxType.expense,
    String? accountId,
    List<String> tags = const [],
  }) async {
    try {
      await _client.from('transactions').insert(Tx.insertMap(
            userId: _uid,
            categoryId: categoryId,
            amount: amount,
            description: description,
            occurredOn: occurredOn,
            type: type,
            accountId: accountId,
            tags: tags,
          ));
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Updates the editable fields of a single transaction (keeps installment
  /// metadata untouched).
  Future<void> update({
    required String id,
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    required TxType type,
    String? accountId,
    List<String> tags = const [],
  }) async {
    String iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    try {
      await _client.from('transactions').update({
        'category_id': categoryId,
        'amount': amount,
        'description': description,
        'occurred_on': iso(occurredOn),
        'type': type.name,
        'account_id': accountId,
        'tags': tags,
      }).eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// [firstDate] advanced by [monthsAhead] months, clamping the day so it never
  /// spills into the following month (Jan 31 + 1 month → Feb 28/29).
  static DateTime installmentDate(DateTime firstDate, int monthsAhead) {
    final base = DateTime(firstDate.year, firstDate.month + monthsAhead, 1);
    final lastDay = DateTime(base.year, base.month + 1, 0).day;
    final day = firstDate.day < lastDay ? firstDate.day : lastDay;
    return DateTime(base.year, base.month, day);
  }

  /// Splits [totalAmount] into [count] parcels that sum back to it exactly.
  /// Works in cents; the remainder (e.g. 100/3) is spread one cent at a time
  /// over the first parcels.
  static List<double> splitInstallmentAmounts(double totalAmount, int count) {
    final totalCents = (totalAmount * 100).round();
    final baseCents = totalCents ~/ count;
    final remainder = totalCents - baseCents * count;
    return [
      for (var i = 0; i < count; i++)
        (baseCents + (i < remainder ? 1 : 0)) / 100,
    ];
  }

  /// Builds the [count] parcel rows sharing [groupId].
  List<Map<String, dynamic>> _installmentRows({
    required String groupId,
    required String? categoryId,
    required double totalAmount,
    required String description,
    required DateTime firstDate,
    required int count,
    String? accountId,
    List<String> tags = const [],
  }) {
    final amounts = splitInstallmentAmounts(totalAmount, count);
    return [
      for (var i = 0; i < count; i++)
        Tx.insertMap(
          userId: _uid,
          categoryId: categoryId,
          amount: amounts[i],
          description: description,
          // Advance one month per parcel, clamping the day to the target
          // month's length so e.g. Jan 31 → Feb 28 (not Mar 2/3).
          occurredOn: installmentDate(firstDate, i),
          type: TxType.expense,
          accountId: accountId,
          installmentGroup: groupId,
          installmentNumber: i + 1,
          installmentTotal: count,
          tags: tags,
        ),
    ];
  }

  /// Creates [count] parcels (one per month starting at [firstDate]) that share
  /// an installment group. Each parcel amount is [totalAmount] / [count].
  Future<void> addInstallments({
    required String? categoryId,
    required double totalAmount,
    required String description,
    required DateTime firstDate,
    required int count,
    String? accountId,
    List<String> tags = const [],
  }) async {
    try {
      await _client.from('transactions').insert(_installmentRows(
            groupId: const Uuid().v4(),
            categoryId: categoryId,
            totalAmount: totalAmount,
            description: description,
            firstDate: firstDate,
            count: count,
            accountId: accountId,
            tags: tags,
          ));
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Rebuilds an installment plan: re-splits [totalAmount] across [count] parcels
  /// (anchored at the old plan's first date) and replaces the old rows. Inserts
  /// the new group *before* deleting the old one so a failure leaves recoverable
  /// duplicates instead of losing data.
  Future<void> replaceInstallmentGroup({
    required String oldGroupId,
    required String? categoryId,
    required double totalAmount,
    required String description,
    required int count,
    String? accountId,
    List<String> tags = const [],
  }) async {
    try {
      final anchorRows = await _client
          .from('transactions')
          .select('occurred_on')
          .eq('installment_group', oldGroupId)
          .order('occurred_on', ascending: true)
          .limit(1);
      final firstDate = anchorRows.isNotEmpty
          ? DateTime.parse(anchorRows.first['occurred_on'] as String)
          : DateTime.now();

      await _client.from('transactions').insert(_installmentRows(
            groupId: const Uuid().v4(),
            categoryId: categoryId,
            totalAmount: totalAmount,
            description: description,
            firstDate: firstDate,
            count: count,
            accountId: accountId,
            tags: tags,
          ));
      await deleteGroup(oldGroupId);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Inserts the two legs of a transfer (expense on source, income on dest)
  /// sharing a [transfer_group] so they can be deleted as a pair.
  Future<void> addTransfer({
    required double amount,
    required DateTime occurredOn,
    required String sourceAccountId,
    required String destAccountId,
    required String sourceDescription,
    required String destDescription,
  }) async {
    try {
      final groupId = const Uuid().v4();
      await _client.from('transactions').insert([
        Tx.insertMap(
          userId: _uid,
          categoryId: null,
          amount: amount,
          description: sourceDescription,
          occurredOn: occurredOn,
          type: TxType.expense,
          accountId: sourceAccountId,
          transferGroup: groupId,
        ),
        Tx.insertMap(
          userId: _uid,
          categoryId: null,
          amount: amount,
          description: destDescription,
          occurredOn: occurredOn,
          type: TxType.income,
          accountId: destAccountId,
          transferGroup: groupId,
        ),
      ]);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('transactions').delete().eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Deletes every parcel of an installment group (used when removing a parcel).
  Future<void> deleteGroup(String groupId) async {
    try {
      await _client
          .from('transactions')
          .delete()
          .eq('installment_group', groupId);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Deletes both legs of a transfer group (used when removing a transfer).
  Future<void> deleteTransferGroup(String groupId) async {
    try {
      await _client
          .from('transactions')
          .delete()
          .eq('transfer_group', groupId);
    } catch (e) {
      throw mapError(e);
    }
  }
}
