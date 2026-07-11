// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether the side drawer is collapsed to a narrow icon rail. This is a
/// device-wide UI preference (like theme/accent/locale), NOT per-account data,
/// so it uses a fixed SharedPreferences key and is deliberately not scoped by
/// `authUserIdProvider` — it must not participate in multi-account isolation.
final drawerCollapsedProvider =
    NotifierProvider<DrawerCollapsedController, bool>(
        DrawerCollapsedController.new);

class DrawerCollapsedController extends Notifier<bool> {
  static const _key = 'drawer_collapsed';

  @override
  bool build() {
    _load();
    return false; // expanded by default
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(_key);
    if (saved != null) state = saved;
  }

  Future<void> toggle() => set(!state);

  Future<void> set(bool collapsed) async {
    state = collapsed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, collapsed);
  }
}

/// The drawer entry the user last opened, highlighted with a pill until the next
/// choice. Purely visual: navigation uses `Navigator.push` (not routes), so this
/// is an ephemeral selection, not a source of truth for the current screen. It
/// resets to null on account change so one account's highlight never carries to
/// the next.
final drawerSelectedProvider =
    NotifierProvider<DrawerSelectedController, String?>(
        DrawerSelectedController.new);

class DrawerSelectedController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String id) => state = id;

  /// Clears the highlight so the pill doesn't persist to the next time the
  /// drawer is opened (called from the shell's onDrawerChanged).
  void clear() => state = null;
}
