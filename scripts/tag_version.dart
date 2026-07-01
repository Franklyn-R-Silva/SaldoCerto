// Cria a tag semver `vX.Y.Z` a partir do `version:` do pubspec.yaml — padroniza
// as tags sem digitar o número à mão.
//
//   dart run scripts/tag_version.dart           (cria a tag local)
//   dart run scripts/tag_version.dart --push     (cria e envia para o origin)
//
// No dia a dia o bump é feito pelo Release Please. Este script serve para a
// PRIMEIRA tag (semear o histórico) ou casos manuais.
import 'dart:io';

String _pubspecVersion() {
  final content = File('pubspec.yaml').readAsStringSync();
  final match =
      RegExp(r'^version:\s*(.+)$', multiLine: true).firstMatch(content);
  final raw = match?.group(1)?.trim() ?? '0.0.0';
  return raw.split('+').first;
}

String _run(List<String> args) =>
    (Process.runSync('git', args).stdout as String).trim();

void main(List<String> argv) {
  final tag = 'v${_pubspecVersion()}';

  if (_run(['status', '--porcelain']).isNotEmpty) {
    stderr.writeln('⚠️  Árvore suja — faça commit do bump antes de taggear, '
        'senão $tag apontará para um commit sem essa versão.');
  }

  if (_run(['tag', '--list', tag]).isNotEmpty) {
    stderr.writeln('✗ A tag $tag já existe. Remova com "git tag -d $tag" '
        'ou suba a versão pelo Release Please.');
    exit(1);
  }

  final created = Process.runSync('git', ['tag', '-a', tag, '-m', 'Release $tag']);
  if (created.exitCode != 0) {
    stderr.writeln(created.stderr);
    exit(1);
  }
  stdout.writeln('✓ Tag $tag criada.');

  if (argv.contains('--push')) {
    final pushed = Process.runSync('git', ['push', 'origin', tag]);
    if (pushed.exitCode != 0) {
      stderr.writeln(pushed.stderr);
      exit(1);
    }
    stdout.writeln('✓ Tag $tag enviada para o origin.');
  } else {
    stdout.writeln('  Envie quando quiser: git push origin $tag');
  }
}
