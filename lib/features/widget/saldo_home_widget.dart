// Dart imports:
import 'dart:io' show Platform;

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:home_widget/home_widget.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/logging/app_logger.dart';

/// Pushes the current month's balance ("saldo") to the Android home-screen
/// widget. Best-effort and fully self-contained: it is a no-op on any platform
/// without the native widget (web/desktop/iOS) and never throws into the UI —
/// if the plugin is missing or no widget is placed, the failure is swallowed.
///
/// The native side (`SaldoWidgetProvider.kt`) reads the keys written here.
class SaldoHomeWidget {
  const SaldoHomeWidget._();

  /// Fully-qualified Android provider class (matches the Kotlin package).
  static const _androidProvider = 'com.franklyn.saldocerto.SaldoWidgetProvider';

  static const _kValue = 'saldo_value';
  static const _kMonth = 'saldo_month';
  static const _kLabel = 'saldo_label';

  static bool get _supported => !kIsWeb && Platform.isAndroid;

  /// Writes the balance + month label and asks the widget to redraw.
  static Future<void> push({required double remaining, required DateTime month, required String saldoLabel}) async {
    if (!_supported) return;
    try {
      await HomeWidget.saveWidgetData<String>(_kValue, Formatters.money(remaining));
      await HomeWidget.saveWidgetData<String>(_kMonth, Formatters.monthYear(month));
      await HomeWidget.saveWidgetData<String>(_kLabel, saldoLabel);
      await HomeWidget.updateWidget(androidName: 'SaldoWidgetProvider', qualifiedAndroidName: _androidProvider);
    } catch (e) {
      // Missing plugin (web), no widget placed, or a native hiccup — non-fatal.
      log.d('Home widget update skipped: $e');
    }
  }

  /// Blanks the widget (the native side shows "—") so a signed-out account's
  /// balance doesn't stay on the home screen.
  static Future<void> clear() async {
    if (!_supported) return;
    try {
      for (final key in [_kValue, _kMonth, _kLabel]) {
        await HomeWidget.saveWidgetData<String>(key, null);
      }
      await HomeWidget.updateWidget(androidName: 'SaldoWidgetProvider', qualifiedAndroidName: _androidProvider);
    } catch (e) {
      log.d('Home widget clear skipped: $e');
    }
  }
}
