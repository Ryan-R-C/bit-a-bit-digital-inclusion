import 'dart:io';

import 'package:test/test.dart';

/// The domain must stay pure Dart so it is tested without Flutter
/// (CLAUDE.md, "Arquitetura").
void main() {
  test('pubspec declares no Flutter dependency', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, isNot(contains('flutter')));
  });

  test('library code imports neither Flutter nor dart:ui', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) {
          final source = file.readAsStringSync();
          return source.contains("'package:flutter") ||
              source.contains("'package:material_ui") ||
              source.contains("'dart:ui'");
        })
        .map((file) => file.path)
        .toList();

    expect(offenders, isEmpty);
  });

  test('library entry point exists', () {
    expect(File('lib/domain.dart').existsSync(), isTrue);
  });
}
