/// A single pending mutation to replay against Supabase when back online.
///
/// Every write in the app is decomposed into one or more of these row-level
/// ops (an installment plan becomes N [OpKind.insert]s; deleting a group
/// becomes N [OpKind.delete]s), so the sync engine stays uniform: it only ever
/// inserts, updates or deletes a single row by [id] on a single [entity].
enum OpKind { insert, update, delete }

extension OpKindName on OpKind {
  String get wire => switch (this) {
        OpKind.insert => 'insert',
        OpKind.update => 'update',
        OpKind.delete => 'delete',
      };

  static OpKind fromWire(String value) => switch (value) {
        'update' => OpKind.update,
        'delete' => OpKind.delete,
        _ => OpKind.insert,
      };
}

/// One queued mutation. Immutable; the local store assigns [seq] on enqueue.
class OutboxOp {
  const OutboxOp({
    required this.seq,
    required this.entity,
    required this.kind,
    required this.id,
    this.payload,
  });

  /// Monotonic queue position (SQLite AUTOINCREMENT). Replayed in this order.
  final int seq;

  /// Supabase table name (e.g. `transactions`, `categories`).
  final String entity;

  final OpKind kind;

  /// Primary-key `id` of the affected row (client-generated for inserts).
  final String id;

  /// Column→value map sent to Supabase. Required for insert/update, null for
  /// delete. For inserts this is the full row (including `id` and `user_id`).
  final Map<String, dynamic>? payload;

  OutboxOp copyWith({int? seq}) => OutboxOp(
        seq: seq ?? this.seq,
        entity: entity,
        kind: kind,
        id: id,
        payload: payload,
      );
}
