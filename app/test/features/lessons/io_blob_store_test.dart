import 'dart:io';

import 'package:app/features/lessons/data/io_blob_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late IoBlobStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('blobs');
    store = IoBlobStore(root);
  });

  tearDown(() => root.delete(recursive: true));

  test('a missing file has length 0 and no bytes', () async {
    expect(await store.length('m/1/a.json'), 0);
    expect(await store.read('m/1/a.json'), isNull);
  });

  test('appends keep the bytes in order, across instances', () async {
    await store.append('m/1/media/a.webp', [1, 2]);
    await IoBlobStore(root).append('m/1/media/a.webp', [3]);

    expect(await store.length('m/1/media/a.webp'), 3);
    expect(await store.read('m/1/media/a.webp'), [1, 2, 3]);
  });

  test('delete and deleteVersion', () async {
    await store.append('m/1/a.json', [1]);
    await store.append('m/1/b.json', [2]);
    await store.append('m/2/a.json', [3]);
    await store.delete('m/1/a.json');
    await store.delete('m/1/missing.json');

    expect(await store.read('m/1/a.json'), isNull);
    await store.deleteVersion('m', 1);
    await store.deleteVersion('m', 9);

    expect(await store.read('m/1/b.json'), isNull);
    expect(await store.read('m/2/a.json'), [3]);
  });
}
