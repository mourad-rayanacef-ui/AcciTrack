import 'dart:io';

/// Usage: dart run tool/check_coverage.dart <minPercentage>
/// Default threshold is 85.
void main(List<String> args) {
  final min = args.isNotEmpty ? double.tryParse(args[0]) ?? 85.0 : 85.0;

  final lcovFile = File('coverage/lcov.info');
  if (!lcovFile.existsSync()) {
    stdout.writeln(
      'coverage/lcov.info not found. Running flutter test --coverage...',
    );
    final result = Process.runSync(
      'flutter',
      ['test', '--coverage'],
      runInShell: true,
      environment: {
        'TEMP': Platform.environment['TEMP'] ?? r'F:\temp',
        'TMP': Platform.environment['TMP'] ?? r'F:\temp',
      },
    );
    if (result.exitCode != 0) {
      stderr.writeln('flutter test --coverage failed:\n${result.stderr}');
      exit(result.exitCode);
    }
  }

  final lines = lcovFile.readAsLinesSync();
  var isGenerated = false;
  var linesFound = 0;
  var linesHit = 0;

  for (final line in lines) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3);
      isGenerated = path.contains('generated') ||
          path.endsWith('.g.dart') ||
          path.endsWith('.freezed.dart');
    } else if (!isGenerated) {
      if (line.startsWith('LF:')) {
        linesFound += int.tryParse(line.substring(3)) ?? 0;
      } else if (line.startsWith('LH:')) {
        linesHit += int.tryParse(line.substring(3)) ?? 0;
      }
    }
  }

  if (linesFound == 0) {
    stderr.writeln('no coverage data found');
    exit(1);
  }

  final percentage = (100.0 * linesHit) / linesFound;
  final formatted = percentage.toStringAsFixed(1);
  stdout.writeln('coverage $formatted% (gate ${min.toInt()}%)');

  if (percentage < min) {
    stderr.writeln(
      'Coverage gate failed: $formatted% is below required ${min.toInt()}%.',
    );
    exit(1);
  }

  exit(0);
}
