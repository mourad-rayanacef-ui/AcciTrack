import 'dart:io';

/// Runs all mobile verification checks in a single cross-platform command:
///
/// 1. dart run tool/check_imports.dart
/// 2. dart run tool/check_no_gallery.dart
/// 3. dart run tool/check_no_string_sql.dart
/// 4. dart run tool/lint_form_schema.dart assets/forms/claim_form.v1.json
/// 5. dart run tool/check_coverage.dart 85
void main(List<String> args) {
  final cleanCoverage =
      args.contains('--clean-coverage') || args.contains('--fresh');
  if (cleanCoverage) {
    final lcov = File('coverage/lcov.info');
    if (lcov.existsSync()) {
      lcov.deleteSync();
    }
  }

  final checks = [
    ['tool/check_imports.dart'],
    ['tool/check_no_gallery.dart'],
    ['tool/check_no_string_sql.dart'],
    ['tool/lint_form_schema.dart', 'assets/forms/claim_form.v1.json'],
    ['tool/check_coverage.dart', '85'],
  ];

  stdout.writeln('--- Running AcciTrack verification checks ---');

  for (final cmd in checks) {
    final result = Process.runSync(
      Platform.resolvedExecutable,
      ['run', ...cmd],
      runInShell: true,
      environment: {
        'TEMP': Platform.environment['TEMP'] ?? r'F:\temp',
        'TMP': Platform.environment['TMP'] ?? r'F:\temp',
      },
    );

    if (result.stdout.toString().trim().isNotEmpty) {
      stdout.write(result.stdout);
    }
    if (result.stderr.toString().trim().isNotEmpty) {
      stderr.write(result.stderr);
    }

    if (result.exitCode != 0) {
      stderr.writeln('Check failed: dart run ${cmd.join(' ')}');
      exit(result.exitCode);
    }
  }

  stdout.writeln('--- All verification checks passed! ---');
  exit(0);
}
