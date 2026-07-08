// Per-account scoping for device-local state.
//
// SharedPreferences is a single device-wide store, so any fixed key (e.g.
// `'tx_templates'`) is shared by *every* account that signs in on the device —
// account A's data then bleeds into account B. To keep accounts isolated,
// device-local per-user state must be keyed by the signed-in user's id.
//
// See CLAUDE.md § "Account isolation (multi-account on one device)".

/// A SharedPreferences key for [base] scoped to [uid].
///
/// Returns `null` when signed out ([uid] is null) — callers treat that as
/// "no account, nothing to load or persist" rather than falling back to a
/// shared, un-scoped key.
String? userScopedKey(String base, String? uid) =>
    uid == null ? null : '${base}__$uid';
