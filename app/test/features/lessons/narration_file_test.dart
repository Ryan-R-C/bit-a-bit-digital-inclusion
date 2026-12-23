import 'dart:io';

import 'package:app/features/lessons/data/io_blob_store.dart';
import 'package:app/features/lessons/data/narration_file_io.dart';
import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('on Android the narration plays from the file of the module', () async {
    final root = await Directory.systemTemp.createTemp('blobs');
    addTearDown(() => root.delete(recursive: true));
    final store = IoBlobStore(root);
    await store.append('m/1/media/l.opus', [1, 2, 3]);

    final path = narrationFilePath(store, 'm/1/media/l.opus')!;

    expect(File(path).readAsBytesSync(), [1, 2, 3]);
  });

  test('module files kept elsewhere have no path', () {
    expect(narrationFilePath(MemoryBlobStore(), 'm/1/media/l.opus'), isNull);
  });
}
