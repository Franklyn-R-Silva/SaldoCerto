// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/error/failure.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/core/offline/offline_sort.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/transactions/domain/competence.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

class TransactionRepository {
  TransactionRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  /// Transactions whose **competence** falls in [range], newest first. The month
  /// axis is competence, not the purchase date, so a credit-card purchase counts
  /// in its invoice month (see [competenceFor]). Rows created before the
  /// `competence_date` column existed fall back to `occurred_on`.
  Future<List<Tx>> fetchForMonth(MonthRange range) {
    return _gateway.readList(
      entity: kEntityTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('transactions')
            .select()
            .eq('user_id', _uid)
            .gte('competence_date', range.startIso)
            .lt('competence_date', range.endIso)
            .order('occurred_on', ascending: false)
            .order('created_at', ascending: false);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityTransactions, _uid);
        final inRange = docs.where((d) {
          // Coalesce to occurred_on for rows synced before the column existed.
          final on = (d['competence_date'] ?? d['occurred_on']) as String?;
          return on != null && on.compareTo(range.startIso) >= 0 && on.compareTo(range.endIso) < 0;
        }).toList()..sort(byOccurredThenCreatedDesc);
        return inRange;
      },
      fromMap: Tx.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Fetches up to [limit] most recent transactions across all months for search.
  Future<List<Tx>> fetchAll({int limit = 250}) {
    return _gateway.readList(
      entity: kEntityTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('transactions')
            .select()
            .eq('user_id', _uid)
            .order('occurred_on', ascending: false)
            .order('created_at', ascending: false)
            .limit(limit);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityTransactions, _uid)
          ..sort(byOccurredThenCreatedDesc);
        return docs.take(limit).toList();
      },
      fromMap: Tx.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Transactions with `occurred_on` in [startInclusive, endExclusive),
  /// oldest first — for reports over several months.
  Future<List<Tx>> fetchBetween(DateTime startInclusive, DateTime endExclusive) {
    final startIso = Formatters.isoDate(startInclusive);
    final endIso = Formatters.isoDate(endExclusive);
    return _gateway.readList(
      entity: kEntityTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('transactions')
            .select()
            .eq('user_id', _uid)
            .gte('occurred_on', startIso)
            .lt('occurred_on', endIso)
            .order('occurred_on');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityTransactions, _uid);
        return docs.where((d) {
          final on = d['occurred_on'] as String?;
          return on != null && on.compareTo(startIso) >= 0 && on.compareTo(endIso) < 0;
        }).toList()..sort(byOccurredAsc);
      },
      fromMap: Tx.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// All parcels sharing an [installmentGroup] (across months). Used to compute
  /// the plan's true total when editing the whole plan, since parcels can differ
  /// by a cent, so `parcel × count` is not exact.
  Future<List<Tx>> fetchInstallmentGroup(String groupId) {
    return _gateway.readList(
      entity: kEntityTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client.from('transactions').select().eq('user_id', _uid).eq('installment_group', groupId);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityTransactions, _uid);
        return docs.where((d) => d['installment_group'] == groupId).toList();
      },
      fromMap: Tx.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Inserts a single transaction and returns its new id. [closingDay] is the
  /// account's credit-card closing day (null for non-cards), used to compute the
  /// invoice-month competence.
  Future<String> add({
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    TxType type = TxType.expense,
    String? accountId,
    int? closingDay,
    List<String> tags = const [],
  }) {
    return _gateway.insert(
      kEntityTransactions,
      _uid,
      Tx.insertMap(
        userId: _uid,
        categoryId: categoryId,
        amount: amount,
        description: description,
        occurredOn: occurredOn,
        competenceDate: competenceFor(occurredOn, closingDay),
        type: type,
        accountId: accountId,
        tags: tags,
      ),
    );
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
    int? closingDay,
    List<String> tags = const [],
  }) {
    return _gateway.update(kEntityTransactions, _uid, id, {
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'occurred_on': Formatters.isoDate(occurredOn),
      // Recompute competence: the date and/or account may have changed.
      'competence_date': Formatters.isoDate(competenceFor(occurredOn, closingDay)),
      'type': type.name,
      'account_id': accountId,
      'tags': tags,
    });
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
    return [for (var i = 0; i < count; i++) (baseCents + (i < remainder ? 1 : 0)) / 100];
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
    int? closingDay,
    List<String> tags = const [],
  }) {
    final amounts = splitInstallmentAmounts(totalAmount, count);
    return [
      for (var i = 0; i < count; i++)
        () {
          // Advance one month per parcel, clamping the day to the target month's
          // length so e.g. Jan 31 → Feb 28 (not Mar 2/3).
          final occurredOn = installmentDate(firstDate, i);
          return Tx.insertMap(
            userId: _uid,
            categoryId: categoryId,
            amount: amounts[i],
            description: description,
            occurredOn: occurredOn,
            competenceDate: competenceFor(occurredOn, closingDay),
            type: TxType.expense,
            accountId: accountId,
            installmentGroup: groupId,
            installmentNumber: i + 1,
            installmentTotal: count,
            tags: tags,
          );
        }(),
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
    int? closingDay,
    List<String> tags = const [],
  }) {
    return _gateway.insertMany(
      kEntityTransactions,
      _uid,
      _installmentRows(
        groupId: const Uuid().v4(),
        categoryId: categoryId,
        totalAmount: totalAmount,
        description: description,
        firstDate: firstDate,
        count: count,
        accountId: accountId,
        closingDay: closingDay,
        tags: tags,
      ),
    );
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
    int? closingDay,
    List<String> tags = const [],
  }) async {
    final firstDate = await _installmentAnchor(oldGroupId);
    await _gateway.insertMany(
      kEntityTransactions,
      _uid,
      _installmentRows(
        groupId: const Uuid().v4(),
        categoryId: categoryId,
        totalAmount: totalAmount,
        description: description,
        firstDate: firstDate,
        count: count,
        accountId: accountId,
        closingDay: closingDay,
        tags: tags,
      ),
    );
    await deleteGroup(oldGroupId);
  }

  /// The earliest `occurred_on` of an installment group — the anchor for a
  /// rebuild. Read from the server when possible, else from the cached mirror,
  /// falling back to today if the group can't be found.
  Future<DateTime> _installmentAnchor(String groupId) async {
    try {
      final rows = await _client
          .from('transactions')
          .select('occurred_on')
          .eq('installment_group', groupId)
          .order('occurred_on', ascending: true)
          .limit(1);
      if (rows.isNotEmpty) {
        return DateTime.parse(rows.first['occurred_on'] as String);
      }
    } catch (e) {
      if (mapError(e).code != FailureCode.network || !_gateway.isOfflineCapable) {
        throw mapError(e);
      }
    }
    final cached = await _gateway.cachedDocs(kEntityTransactions, _uid);
    final dates =
        cached
            .where((d) => d['installment_group'] == groupId)
            .map((d) => d['occurred_on'] as String?)
            .whereType<String>()
            .toList()
          ..sort();
    return dates.isEmpty ? DateTime.now() : DateTime.parse(dates.first);
  }

  /// Inserts the two legs of a transfer (expense on source, income on dest)
  /// sharing a [transfer_group] so they can be deleted as a pair.
  ///
  /// [sourceClosingDay]/[destClosingDay] are the credit-card closing days of the
  /// respective accounts (null for non-cards), so a transfer leg on a card lands
  /// on the card's invoice month — the same competence rule every other card
  /// movement follows (see [competenceFor]). Without this a card leg silently
  /// defaulted to its purchase month and showed in the wrong month.
  Future<void> addTransfer({
    required double amount,
    required DateTime occurredOn,
    required String sourceAccountId,
    required String destAccountId,
    required String sourceDescription,
    required String destDescription,
    int? sourceClosingDay,
    int? destClosingDay,
  }) {
    final groupId = const Uuid().v4();
    return _gateway.insertMany(kEntityTransactions, _uid, [
      Tx.insertMap(
        userId: _uid,
        categoryId: null,
        amount: amount,
        description: sourceDescription,
        occurredOn: occurredOn,
        competenceDate: competenceFor(occurredOn, sourceClosingDay),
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
        competenceDate: competenceFor(occurredOn, destClosingDay),
        type: TxType.income,
        accountId: destAccountId,
        transferGroup: groupId,
      ),
    ]);
  }

  Future<void> delete(String id) => _gateway.delete(kEntityTransactions, id);

  /// Deletes every parcel of an installment group (used when removing a parcel).
  Future<void> deleteGroup(String groupId) =>
      _gateway.deleteBy(kEntityTransactions, _uid, 'installment_group', groupId);

  /// Deletes both legs of a transfer group (used when removing a transfer).
  Future<void> deleteTransferGroup(String groupId) =>
      _gateway.deleteBy(kEntityTransactions, _uid, 'transfer_group', groupId);
}
