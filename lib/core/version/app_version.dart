// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// App version string for display, e.g. `v1.0.0 (1)`.
///
/// The number is read from the platform package info, whose source of truth is
/// `version:` in pubspec.yaml (bumped by Release Please) — never hardcoded.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return 'v${info.version} (${info.buildNumber})';
});
