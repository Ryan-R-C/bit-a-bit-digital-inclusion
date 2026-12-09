import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:test/test.dart';

/// Behaviour every [BlobStore] must have. Keys look like
/// `<moduleId>/<version>/<path>`.
void blobStoreContract(Future<BlobStore> Function() create) {
  late BlobStore store;

  setUp(() async => store = await create());

  test('a missing file has length 0 and no bytes', () async {
    expect(await store.length('m/1/a.json'), 0);
    expect(await store.read('m/1/a.json'), isNull);
  });

  test('appends keep the bytes in order', () async {
    await store.append('m/1/media/a.webp', [1, 2]);
    await store.append('m/1/media/a.webp', [3]);

    expect(await store.length('m/1/media/a.webp'), 3);
    expect(await store.read('m/1/media/a.webp'), Uint8List.fromList([1, 2, 3]));
  });

  test('delete removes one file', () async {
    await store.append('m/1/a.json', [1]);
    await store.append('m/1/b.json', [2]);
    await store.delete('m/1/a.json');

    expect(await store.read('m/1/a.json'), isNull);
    expect(await store.read('m/1/b.json'), [2]);
  });

  test('deleteVersion removes only that module version', () async {
    await store.append('m/1/a.json', [1]);
    await store.append('m/2/a.json', [2]);
    await store.append('n/1/a.json', [3]);
    await store.deleteVersion('m', 1);

    expect(await store.read('m/1/a.json'), isNull);
    expect(await store.read('m/2/a.json'), [2]);
    expect(await store.read('n/1/a.json'), [3]);
  });
}
