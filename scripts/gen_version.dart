// Gera `version.json` na raiz com a versão (de pubspec.yaml) + metadados de git
// (describe/commit/data do build). Rode antes de buildar/deploy:
//
//   dart run scripts/gen_version.dart
//
// `version.json` é gitignored: é um artefato de build, não código-fonte. A fonte
// da verdade da versão é o campo `version:` do pubspec.yaml (bump pelo Release Please).
import 'dart:convert';
import 'dart:io';

String? _git(List<String> args) {
  try {
    final result = Process.runSync('git', args);
    if (result.exitCode != 0) return null;
    final out = (result.stdout as String).trim();
    return out.isEmpty ? null : out;
  } catch (_) {
    return null; // fora de um repo git (ex.: build a partir de tarball)
  }
}

String _pubspecVersion() {
  final content = File('pubspec.yaml').readAsStringSync();
  final match =
      RegExp(r'^version:\s*(.+)$', multiLine: true).firstMatch(content);
  final raw = match?.group(1)?.trim() ?? '0.0.0';
  return raw.split('+').first; // descarta o build number (+N)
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
      '(${info['gitDescribe'] ?? 'sem git'}) @ ${info['builtAt']}');
}
