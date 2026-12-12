import 'dart:io';

/// Enforces layering and import boundaries:
///
/// 1. presentation never imports firebase_*, drift, or any data/ path.
/// 2. domain imports no Flutter UI or Firebase packages.
/// 3. No feature imports another feature's data/ or presentation/.
void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln(
      'Error: lib directory not found in ${Directory.current.path}',
    );
    exit(1);
  }

  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.contains('.g.dart'))
      .toList();

  final violations = <String>[];
  final importRegex = RegExp(r'''^(?:import|export)\s+['"]([^'"]+)['"]''');

  for (final file in files) {
    final normalizedPath = file.path.replaceAll(r'\', '/');
    final lines = file.readAsLinesSync();

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (!line.startsWith('import ') && !line.startsWith('export ')) continue;

      final match = importRegex.firstMatch(line);
      if (match == null) continue;
      final uri = match.group(1)!;

      // Rule 1: presentation never imports firebase_*, drift, or data/
      if (normalizedPath.contains('/presentation/')) {
        if (uri.startsWith('package:firebase_') ||
            uri.startsWith('package:cloud_firestore') ||
            uri.startsWith('package:drift') ||
            uri.contains('/data/')) {
          violations.add(
            '${file.path}:${i + 1} - Rule 1 violation: '
            'presentation layer cannot import Firebase, Drift, '
            'or data paths: $uri',
          );
        }
      }

      // Rule 2: domain imports no Flutter UI or Firebase packages
      if (normalizedPath.contains('/domain/')) {
        if (uri.startsWith('package:flutter/material.dart') ||
            uri.startsWith('package:flutter/cupertino.dart') ||
            uri.startsWith('package:flutter/widgets.dart') ||
            uri.startsWith('package:firebase_') ||
            uri.startsWith('package:cloud_firestore')) {
          violations.add(
            '${file.path}:${i + 1} - Rule 2 violation: '
            'domain layer cannot import Flutter UI or Firebase: $uri',
          );
        }
      }

      // Rule 3: No feature imports another feature's data/ or presentation/
      final featureMatch =
          RegExp('/features/([^/]+)/').firstMatch(normalizedPath);
      if (featureMatch != null) {
        final currentFeature = featureMatch.group(1)!;
        final targetFeatureMatch = RegExp(
          '(?:package:mobile/features/|features/)([^/]+)/(data|presentation)/',
        ).firstMatch(uri);
        if (targetFeatureMatch != null) {
          final targetFeature = targetFeatureMatch.group(1)!;
          final targetLayer = targetFeatureMatch.group(2)!;
          if (targetFeature != currentFeature) {
            violations.add(
              '${file.path}:${i + 1} - Rule 3 violation: '
              'feature "$currentFeature" cannot import "$targetLayer" '
              'of feature "$targetFeature": $uri',
            );
          }
        }
      }
    }
  }

  if (violations.isNotEmpty) {
    stderr.writeln(
      'Import check failed with ${violations.length} violations:',
    );
    for (final v in violations) {
      stderr.writeln('  $v');
    }
    exit(1);
  }

  stdout.writeln('check_imports: all import rules passed.');
  exit(0);
}
