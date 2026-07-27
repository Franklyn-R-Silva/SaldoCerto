// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// The app runs as "two apps in one": the personal finance app, and the company
/// (business) app. [AppContext] is the currently active one — a second
/// re-keying axis alongside `authUserIdProvider`.
///
/// Company data controllers watch [activeContextProvider] in their `build()`
/// (as every data controller already watches `authUserIdProvider`) so switching
/// context refetches the right books and never bleeds personal ↔ company.
sealed class AppContext {
  const AppContext();

  /// The active company id, or null when in personal mode.
  String? get companyId => switch (this) {
    PersonalContext() => null,
    CompanyContext(:final id) => id,
  };

  bool get isCompany => this is CompanyContext;
}

/// The personal finance app (the original SaldoCerto experience).
final class PersonalContext extends AppContext {
  const PersonalContext();
}

/// A specific company's books, shared with that company's members.
final class CompanyContext extends AppContext {
  const CompanyContext(this.id);
  final String id;
}

/// The active [AppContext], persisted per-account. Defaults to personal.
///
/// Isolation: the persisted key is scoped to the signed-in user id and re-keyed
/// on account change (see CLAUDE.md § "Account isolation"), so the selected
/// company never carries over to another account on a shared device. A slow
/// async read can't clobber a newer account — the load bails if the key changed.
final activeContextProvider = NotifierProvider<ActiveContext, AppContext>(ActiveContext.new);

class ActiveContext extends Notifier<AppContext> {
  static const _base = 'active_context';
  static const _personalValue = 'personal';
  static const _companyPrefix = 'company:';

  String? _key;

  @override
  AppContext build() {
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return const PersonalContext();
    // Restore the last-selected context asynchronously; defaults to personal
    // until the read settles.
    _restore(_key!);
    return const PersonalContext();
  }

  Future<void> _restore(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    // Bail if a newer account was selected while we awaited the read.
    if (_key != key || raw == null || raw == _personalValue) return;
    if (raw.startsWith(_companyPrefix)) {
      state = CompanyContext(raw.substring(_companyPrefix.length));
    }
  }

  Future<void> _persist(String value) async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  /// Switch to the personal finance app.
  void setPersonal() {
    state = const PersonalContext();
    _persist(_personalValue);
  }

  /// Switch to a company's books.
  void setCompany(String companyId) {
    state = CompanyContext(companyId);
    _persist('$_companyPrefix$companyId');
  }
}
