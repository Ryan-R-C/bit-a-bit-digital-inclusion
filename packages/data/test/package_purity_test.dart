import 'dart:io';

import 'package:test/test.dart';

/// The data layer runs on Android and on the web, so its library code
/// uses neither Flutter nor `dart:io` (CLAUDE.md, rule 3 and decision 10).
void main() {
  test('pubspec declares no Flutter dependency', () {
    expect(File('pubspec.yaml').readAsStringSync(), isNot(contains('flutter')));
  });

  test('library code imports neither Flutter nor dart:io', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) {
          final source = file.readAsStringSync();
          return source.contains("'package:flutter") ||
              source.contains("'dart:io'") ||
              source.contains("'package:path_provider");
        })
        .map((file) => file.path)
        .toList();

    expect(offenders, isEmpty);
  });

  test('no download address is fixed in the code', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => RegExp(r'https?://').hasMatch(file.readAsStringSync()))
        .map((file) => file.path)
        .toList();

    expect(offenders, isEmpty);
  });
}
