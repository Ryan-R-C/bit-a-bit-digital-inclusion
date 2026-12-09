import 'package:data/data.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:test/test.dart';

import 'blob_store_contract.dart';

void main() {
  group('MemoryBlobStore', () {
    blobStoreContract(() async => MemoryBlobStore());
  });

  group('SembastBlobStore', () {
    blobStoreContract(() async => SembastBlobStore(newDatabaseFactoryMemory()));

    test('keeps the bytes after it is opened again', () async {
      final factory = databaseFactoryMemoryFs;
      final first = SembastBlobStore(factory, prefix: 'reopen');
      await first.deleteVersion('m', 1);
      await first.append('m/1/a.json', [7, 8]);
      await first.close();

      final second = SembastBlobStore(factory, prefix: 'reopen');
      expect(await second.read('m/1/a.json'), [7, 8]);
      await second.deleteVersion('m', 1);
    });
  });
}
