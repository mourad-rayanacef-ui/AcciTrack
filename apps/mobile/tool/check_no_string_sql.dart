import 'dart:io';

/// Local SQL must use typed Drift queries or bound variables only.
/// String-built SQL interpolation is forbidden.
void main() {
  final bannedRegex = RegExp(
    r'customSelect\(.*\$|customStatement\(.*\$|rawQuery|rawInsert|rawUpdate|rawDelete',
  );

  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln('lib directory not found.');
    exit(1);
  }

  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  final violations = <String>[];

  for (final file in files) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (bannedRegex.hasMatch(lines[i])) {
        violations.add(
          '${file.path}:${i + 1} - Forbidden string-built SQL: '
          '"${lines[i].trim()}"',
        );
      }
    }
  }

  if (violations.isNotEmpty) {
    stderr.writeln(
      'String-built SQL is forbidden. '
      'Use Drift typed API or Variable placeholders:',
    );
    for (final v in violations) {
      stderr.writeln('  $v');
    }
    exit(1);
  }

  stdout.writeln('no-string-sql check passed');
  exit(0);
}
