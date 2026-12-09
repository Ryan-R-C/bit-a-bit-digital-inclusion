import 'dart:io';

import 'package:app/features/lessons/data/content_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('without configuration there is no content origin', () {
    expect(contentBaseUri(), isNull);
    expect(contentBaseUri(''), isNull);
    expect(contentBaseUri('not a url'), isNull);
    expect(contentBaseUri('ftp://content.test/'), isNull);
  });

  test('reads an http(s) origin from the configuration', () {
    expect(
      contentBaseUri(' https://content.test/root/ '),
      Uri.parse('https://content.test/root/'),
    );
  });

  test('no download address is fixed in the app code', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => RegExp('https?://').hasMatch(file.readAsStringSync()))
        .map((file) => file.path)
        .toList();

    expect(offenders, isEmpty);
  });

  test('the web storage never imports path_provider', () {
    final web = File('lib/features/lessons/data/local_storage_web.dart')
        .readAsStringSync();
    final shared = File('lib/features/lessons/data/local_storage.dart')
        .readAsStringSync();

    expect(web, isNot(contains('package:path_provider')));
    expect(web, isNot(contains("'dart:io'")));
    expect(web, isNot(contains('io_blob_store.dart')));
    expect(shared, isNot(contains('package:path_provider')));
    expect(shared, contains('if (dart.library.js_interop)'));
  });
}
