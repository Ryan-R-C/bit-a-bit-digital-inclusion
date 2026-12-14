import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// CLAUDE.md, rule 1: no third-party analytics, ads, purchases or remote
/// fonts. Checks every package in the workspace lock file, direct or not.
const _forbiddenPatterns = <String>[
  'analytics',
  'firebase',
  'crashlytics',
  'google_mobile_ads',
  '_ads',
  'admob',
  'in_app_purchase',
  'purchases_',
  'google_fonts',
  'mixpanel',
  'amplitude',
  'appsflyer',
  'adjust_sdk',
  'facebook',
  'segment_',
];

List<String> lockedPackageNames(String lockFile) {
  final names = <String>[];
  var inPackages = false;
  // Normalize line endings first (handle CRLF from pubspec.lock on Windows).
  final normalized = lockFile.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  for (final line in normalized.split('\n')) {
    if (line.startsWith('packages:')) {
      inPackages = true;
      continue;
    }
    if (inPackages && line.isNotEmpty && !line.startsWith(' ')) break;
    final match = RegExp(r'^  ([a-z0-9_]+):$').firstMatch(line);
    if (inPackages && match != null) names.add(match.group(1)!);
  }
  return names;
}

List<String> forbiddenPackages(Iterable<String> names) => [
  for (final name in names)
    if (_forbiddenPatterns.any(name.contains)) name,
];

void main() {
  test('reads package names from a lock file', () {
    const lock = '''
packages:
  firebase_analytics:
    dependency: "direct main"
    version: "1.0.0"
  path:
    dependency: transitive
sdks:
  dart: ">=3.14.0"
''';

    expect(lockedPackageNames(lock), ['firebase_analytics', 'path']);
  });

  test('flags analytics, ads, purchases and remote fonts', () {
    expect(
      forbiddenPackages([
        'firebase_analytics',
        'google_mobile_ads',
        'in_app_purchase',
        'google_fonts',
        'flutter_riverpod',
        'path',
      ]),
      [
        'firebase_analytics',
        'google_mobile_ads',
        'in_app_purchase',
        'google_fonts',
      ],
    );
  });

  test('workspace lock file has no forbidden package (rule 1)', () {
    final lock = File('../pubspec.lock').readAsStringSync();
    final names = lockedPackageNames(lock);

    expect(names, contains('flutter_riverpod'));
    expect(forbiddenPackages(names), isEmpty);
  });
}
