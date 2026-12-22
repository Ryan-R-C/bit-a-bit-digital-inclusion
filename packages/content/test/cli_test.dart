import 'dart:io';

import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('the command exits with 0 for valid content', () {
    final out = StringBuffer();
    expect(runValidateCommand([fixtureRoot], out), 0, reason: '$out');
    expect(out.toString(), contains('0 errors'));
  });

  test('the command exits with 1 and lists the errors', () {
    final dir = Directory.systemTemp.createTempSync('content-cli-');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/catalog.json').writeAsStringSync(
      '{"schemaVersion": 1, "modules": [{"id": "x", "title": "X", "version": 1, '
      '"sizeBytes": 0}]}',
    );
    final out = StringBuffer();
    expect(runValidateCommand([dir.path], out), 1);
    expect(out.toString(), contains('error'));
    expect(out.toString(), contains('modules/x'));
  });

  test('the command shows usage without a path', () {
    final out = StringBuffer();
    expect(runValidateCommand([], out), 64);
    expect(out.toString(), contains('Usage'));
  });
}
