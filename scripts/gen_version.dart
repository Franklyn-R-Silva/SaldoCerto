// Writes `version.json` at the root with the version (from pubspec.yaml) + git
// metadata (describe/commit/build date). Run it before building/deploying:
//
//   dart run scripts/gen_version.dart
//
// `version.json` is gitignored: it is a build artifact, not source code. The source
// of truth for the version is the `version:` field in pubspec.yaml (bumped by Release Please).
import 'dart:convert';
import 'dart:io';

String? _git(List<String> args) {
  try {
    final result = Process.runSync('git', args);
    if (result.exitCode != 0) return null;
    final out = (result.stdout as String).trim();
    return out.isEmpty ? null : out;
  } catch (_) {
    return null; // outside a git repo (e.g. building from a tarball)
  }
}

String _pubspecVersion() {
  final content = File('pubspec.yaml').readAsStringSync();
  final match =
      RegExp(r'^version:\s*(.+)$', multiLine: true).firstMatch(content);
  final raw = match?.group(1)?.trim() ?? '0.0.0';
  return raw.split('+').first; // drops the build number (+N)
}

void main() {
  final info = <String, dynamic>{
    'version': _pubspecVersion(),
    'gitDescribe': _git(['describe', '--tags', '--always', '--dirty']),
    'commit': _git(['rev-parse', '--short', 'HEAD']),
    'builtAt': DateTime.now().toUtc().toIso8601String(),
  };

  File('version.json')
      .writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(info)}\n');

  stdout.writeln('[version] ${info['version']} '
      '(${info['gitDescribe'] ?? 'no git'}) @ ${info['builtAt']}');
}
