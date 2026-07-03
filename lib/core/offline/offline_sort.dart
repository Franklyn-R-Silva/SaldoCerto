/// Comparators that reproduce a Supabase `.order(...)` in Dart when a repository
/// serves its cached mirror offline.
///
/// All are tolerant of missing keys: a row inserted locally may not yet carry
/// server-assigned columns (`created_at`), and such rows sort last so freshly
/// added items don't jump to the top of an ascending list.
library;

int _cmpString(Object? a, Object? b, {bool descending = false}) {
  final sa = a as String?;
  final sb = b as String?;
  if (sa == null && sb == null) return 0;
  if (sa == null) return 1; // nulls always last, regardless of direction
  if (sb == null) return -1;
  final c = sa.compareTo(sb);
  return descending ? -c : c;
}

int _cmpNum(Object? a, Object? b) {
  final na = a is num ? a : null;
  final nb = b is num ? b : null;
  if (na == null && nb == null) return 0;
  if (na == null) return 1;
  if (nb == null) return -1;
  return na.compareTo(nb);
}

/// `.order('created_at')` — oldest first (categories, accounts, goals).
int byCreatedAtAsc(Map<String, dynamic> a, Map<String, dynamic> b) =>
    _cmpString(a['created_at'], b['created_at']);

/// `.order('due_day')` — recurring bills by day of month.
int byDueDayAsc(Map<String, dynamic> a, Map<String, dynamic> b) =>
    _cmpNum(a['due_day'], b['due_day']);

/// `.order('occurred_on', desc).order('created_at', desc)` — the transaction
/// list order (newest activity first, ties broken by insertion recency).
int byOccurredThenCreatedDesc(
    Map<String, dynamic> a, Map<String, dynamic> b) {
  final byDate = _cmpString(a['occurred_on'], b['occurred_on'], descending: true);
  if (byDate != 0) return byDate;
  return _cmpString(a['created_at'], b['created_at'], descending: true);
}

/// `.order('occurred_on')` — oldest first (reports over a span).
int byOccurredAsc(Map<String, dynamic> a, Map<String, dynamic> b) =>
    _cmpString(a['occurred_on'], b['occurred_on']);
