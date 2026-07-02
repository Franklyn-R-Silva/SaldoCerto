// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's selected locale. `null` = follow the system language.
final localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  static const _key = 'app_locale';

  @override
  Locale? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final code = sp.getString(_key);
    if (code != null && code.isNotEmpty) state = Locale(code);
  }

  /// Sets the app language (or `null` to follow the system) and persists it.
  Future<void> setLocale(Locale? locale) async {
    state = locale;
    final sp = await SharedPreferences.getInstance();
    if (locale == null) {
      await sp.remove(_key);
    } else {
      await sp.setString(_key, locale.languageCode);
    }
  }
}
