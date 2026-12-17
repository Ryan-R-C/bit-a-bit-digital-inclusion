import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:content/content.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const fixtureRoot = 'test/fixtures/content';
const moduleDir = 'modules/example-module';
const moduleFile = '$moduleDir/module.json';
const lesson1File = '$moduleDir/lessons/example-lesson-1.json';
const lesson2File = '$moduleDir/lessons/example-lesson-2.json';

/// Loads the on-disk example content into memory, so each test can break it.
MemorySource loadExample() {
  final files = <String, Uint8List>{};
  for (final entity in Directory(fixtureRoot).listSync(recursive: true)) {
    if (entity is File) {
      final relative = p.posix.joinAll(
        p.split(p.relative(entity.path, from: fixtureRoot)),
      );
      files[relative] = entity.readAsBytesSync();
    }
  }
  return MemorySource(files);
}

/// Decodes [path], lets [edit] change it and writes it back.
void editJson(
  MemorySource source,
  String path,
  void Function(Map<String, Object?> json) edit,
) {
  final json = jsonDecode(source.readString(path)) as Map<String, Object?>;
  edit(json);
  source.writeString(path, jsonEncode(json));
}

Map<String, Object?> question(Map<String, Object?> lesson, int index) =>
    (lesson['questions']! as List<Object?>)[index]! as Map<String, Object?>;

List<Object?> listAt(Map<String, Object?> json, String key) =>
    json[key]! as List<Object?>;

Map<String, Object?> objectAt(List<Object?> list, int index) =>
    list[index]! as Map<String, Object?>;

ValidationReport validateExampleModule(MemorySource source) =>
    validateModule(source, moduleDir);

/// Matches a report that has an issue with [code], and optionally [severity]
/// and a location that contains [at].
Matcher hasIssue(IssueCode code, {Severity? severity, String? at}) =>
    predicate<ValidationReport>(
      (report) => report.issues.any(
        (issue) =>
            issue.code == code &&
            (severity == null || issue.severity == severity) &&
            (at == null || issue.location.contains(at)),
      ),
      'has issue $code${at == null ? '' : ' at $at'}',
    );

Matcher hasNoErrors() => predicate<ValidationReport>(
      (report) => report.errors.isEmpty,
      'has no errors',
    );

/// Prints the report when a matcher fails, to make failures readable.
void expectReport(ValidationReport report, Matcher matcher) =>
    expect(report, matcher, reason: report.format());
