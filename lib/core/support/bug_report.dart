// Dart imports:
import 'dart:io' show Platform;

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:saldocerto/core/logging/app_logger.dart';

/// Where bug reports are sent (matches the privacy policy contact).
const _supportEmail = 'franklyn.dev.mobile@gmail.com';

/// SharedPreferences key holding a one-line summary of the last fatal crash, so
/// the next launch can offer to report it.
const _lastCrashKey = 'last_crash_summary';

/// Persist a short summary of a fatal crash so it survives the restart and the
/// user can be offered to report it next launch. Best-effort; never throws.
Future<void> saveLastCrash(Object error, StackTrace? stack) async {
  try {
    final head = (stack?.toString() ?? '').split('\n').take(8).join('\n');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCrashKey, '$error\n$head'.trim());
  } catch (_) {
    // Reporting must never itself crash the crash handler.
  }
}

/// Returns the stored crash summary (and clears it), or null if none.
Future<String?> takeLastCrash() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_lastCrashKey);
    if (value != null) await prefs.remove(_lastCrashKey);
    return value;
  } catch (_) {
    return null;
  }
}

/// Opens the email client pre-filled with app/device info to report a bug or a
/// captured [crashDetails]. Returns false if no mail client could be opened.
Future<bool> reportBug({String? crashDetails}) async {
  var version = '';
  try {
    final info = await PackageInfo.fromPlatform();
    version = '${info.version}+${info.buildNumber}';
  } catch (_) {}
  final platform = kIsWeb ? 'web' : Platform.operatingSystem;

  final body = StringBuffer()
    ..writeln('Descreva o problema (o que você fez, o que esperava e o que aconteceu):')
    ..writeln()
    ..writeln()
    ..writeln('———')
    ..writeln('App: SaldoCerto $version')
    ..writeln('Plataforma: $platform');
  if (crashDetails != null && crashDetails.trim().isNotEmpty) {
    body
      ..writeln('Detalhes do erro:')
      ..writeln(crashDetails.trim());
  }

  final uri = Uri(
    scheme: 'mailto',
    path: _supportEmail,
    query:
        'subject=${Uri.encodeComponent('Bug — SaldoCerto $version')}'
        '&body=${Uri.encodeComponent(body.toString())}',
  );
  try {
    return await launchUrl(uri);
  } catch (e) {
    log.w('Não foi possível abrir o e-mail de report: $e');
    return false;
  }
}
