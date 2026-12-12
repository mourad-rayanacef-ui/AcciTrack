import 'dart:io';

/// Decision D3: photos only from the in-app camera.
/// Banned: image_picker, file_picker, gallery selection, etc.
void main() {
  final bannedRegex = RegExp(
    r'image_picker|file_picker|ImageSource\.gallery|FilePicker|pickImage|pickMultiImage|pickMedia',
  );

  final filesToCheck = <File>[];
  final pubspec = File('pubspec.yaml');
  if (pubspec.existsSync()) {
    filesToCheck.add(pubspec);
  }

  final libDir = Directory('lib');
  if (libDir.existsSync()) {
    filesToCheck.addAll(
      libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart')),
    );
  }

  final violations = <String>[];

  for (final file in filesToCheck) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (bannedRegex.hasMatch(lines[i])) {
        violations.add(
          '${file.path}:${i + 1} - Banned gallery/picker pattern: "${lines[i].trim()}"',
        );
      }
    }
  }

  if (violations.isNotEmpty) {
    stderr.writeln('Gallery or file picking is forbidden (decision D3):');
    for (final v in violations) {
      stderr.writeln('  $v');
    }
    exit(1);
  }

  stdout.writeln('no-gallery check passed');
  exit(0);
}
