// Creates the semver tag `vX.Y.Z` from the `version:` in pubspec.yaml, so tags
// stay consistent without typing the number by hand.
//
//   dart run scripts/tag_version.dart           (creates the local tag)
//   dart run scripts/tag_version.dart --push     (creates it and pushes to origin)
//
// Day to day the bump is done by Release Please. This script is for the
// FIRST tag (seeding the history) or manual cases.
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
    stderr.writeln('⚠️  Dirty tree: commit the bump before tagging, '
        'or $tag will point to a commit without this version.');
  }

  if (_run(['tag', '--list', tag]).isNotEmpty) {
    stderr.writeln('✗ Tag $tag already exists. Remove it with "git tag -d $tag" '
        'or bump the version through Release Please.');
    exit(1);
  }

  final created = Process.runSync('git', ['tag', '-a', tag, '-m', 'Release $tag']);
  if (created.exitCode != 0) {
    stderr.writeln(created.stderr);
    exit(1);
  }
  stdout.writeln('✓ Tag $tag created.');

  if (argv.contains('--push')) {
    final pushed = Process.runSync('git', ['push', 'origin', tag]);
    if (pushed.exitCode != 0) {
      stderr.writeln(pushed.stderr);
      exit(1);
    }
    stdout.writeln('✓ Tag $tag pushed to origin.');
  } else {
    stdout.writeln('  Push it whenever you want: git push origin $tag');
  }
}
