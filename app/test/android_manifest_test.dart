import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The release build reads only the main manifest; the debug and profile
/// ones add INTERNET for development, which hid its absence.
void main() {
  test('release builds may use the network (downloads, class, sync)', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('<uses-permission android:name="android.permission.INTERNET"'),
    );
  });
}
