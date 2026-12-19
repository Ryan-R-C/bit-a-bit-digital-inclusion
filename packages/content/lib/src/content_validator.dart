import 'package:crypto/crypto.dart';

import 'issue.dart';
import 'json_object.dart';
import 'limits.dart';
import 'module_validator.dart';
import 'source.dart';

const catalogFile = 'catalog.json';
const modulesDir = 'modules';
const rulesFile = 'rules.json';

final _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');

/// Validates a content root: `catalog.json` and every module in `modules/`.
///
/// The catalog is how the app learns that a module changed: it lists each
/// module's id, version and size, and the app downloads a module again
/// when the catalog version is greater than the one it has (RN-06, RN-33).
/// Each file of a module is listed with its size and SHA-256, so the app
/// can resume a download file by file and check its integrity.
///
/// `rules.json` holds the numbers of the game rules (RN-22, RN-28, RN-29).
ValidationReport validateContent(ContentSource source) {
  final issues = <ValidationIssue>[];
  final sink = IssueSink(catalogFile, issues);
  _checkRules(source, issues);

  final moduleIds = source.listDirectories(modulesDir).toSet();
  final listed = <String>{};

  if (!source.fileExists(catalogFile)) {
    sink.error(IssueCode.missingFile, '', 'The catalog does not exist.');
  } else if (parseJsonObject(source.readString(catalogFile), sink)
      case final map?) {
    final catalog = JsonObject(sink, '', map, 'catalog');
    final schemaVersion = catalog.integer('schemaVersion');
    if (schemaVersion != null && schemaVersion != supportedSchemaVersion) {
      sink.error(
        IssueCode.unsupportedSchemaVersion,
        catalog.at('schemaVersion'),
        'This validator knows schema version $supportedSchemaVersion, '
        'not $schemaVersion.',
      );
    }
    for (final entry in catalog.objects('modules', 'catalogEntry')) {
      final id = entry.id('id');
      final title = entry.text('title');
      final version = entry.integer('version');
      final size = entry.integer('sizeBytes');
      if (id == null) continue;
      if (!listed.add(id)) {
        sink.error(
          IssueCode.duplicateId,
          entry.at('id'),
          'The module "$id" is listed twice.',
        );
        continue;
      }
      final dir = '$modulesDir/$id';
      if (!moduleIds.contains(id)) {
        issues.add(
          ValidationIssue(
            Severity.error,
            IssueCode.missingFile,
            dir,
            'The catalog lists "$id", but there is no module directory.',
          ),
        );
        continue;
      }
      final summary = checkModule(source, dir);
      issues.addAll(summary.issues);
      for (final MapEntry(key: file, value: status)
          in summary.lessonStatuses.entries) {
        if (status != 'draft') continue;
        issues.add(
          ValidationIssue(
            Severity.error,
            IssueCode.draftInCatalog,
            '$file#/status',
            'A module in the catalog has only ready lessons. Take the module '
                'out of the catalog or finish the lesson.',
          ),
        );
      }
      if (title != null && summary.title != null && title != summary.title) {
        sink.error(
          IssueCode.catalogMismatch,
          entry.at('title'),
          'O título no catálogo é "$title", mas o módulo tem o título '
          '"${summary.title}". Use o título do módulo no catálogo.',
        );
      }
      if (version != null &&
          summary.version != null &&
          version != summary.version) {
        sink.error(
          IssueCode.catalogMismatch,
          entry.at('version'),
          'The catalog says version $version, but the module has version '
          '${summary.version}.',
        );
      }
      if (size != null && size != summary.sizeBytes) {
        sink.error(
          IssueCode.catalogMismatch,
          entry.at('sizeBytes'),
          'The catalog says $size bytes, but the module has '
          '${summary.sizeBytes} bytes.',
        );
      }
      _checkFiles(source, entry, dir);
    }
  }

  for (final id in moduleIds.difference(listed)) {
    final dir = '$modulesDir/$id';
    final summary = checkModule(source, dir);
    final statuses = summary.lessonStatuses.values;
    final onlyDrafts =
        statuses.isNotEmpty && statuses.every((status) => status == 'draft');
    issues
      ..add(
        onlyDrafts
            ? ValidationIssue(
                Severity.warning,
                IssueCode.unpublishedDraft,
                dir,
                'Unpublished draft: the module is not in $catalogFile and '
                'all its lessons are drafts.',
              )
            : ValidationIssue(
                Severity.error,
                IssueCode.notInCatalog,
                dir,
                'The module is not listed in $catalogFile, so the app never '
                'sees it. Only a module whose lessons are all drafts may stay '
                'out of the catalog.',
              ),
      )
      ..addAll(summary.issues);
  }
  return ValidationReport(issues);
}

void _checkFiles(ContentSource source, JsonObject entry, String dir) {
  final sink = entry.sink;
  final actual = {
    for (final file in source.listFiles(dir)) file.substring(dir.length + 1),
  };
  final listed = <String>{};
  final files = entry.objects('files', 'catalogFile');
  for (final file in files) {
    final path = file.text('path');
    final size = file.integer('sizeBytes');
    final hash = file.text('sha256');
    if (hash != null && !_sha256Pattern.hasMatch(hash)) {
      sink.error(
        IssueCode.invalidValue,
        file.at('sha256'),
        'The SHA-256 must be 64 lowercase hexadecimal digits.',
      );
    }
    if (path == null || !listed.add(path) || !actual.contains(path)) continue;
    final bytes = source.readBytes('$dir/$path');
    if (size != null && size != bytes.length) {
      sink.error(
        IssueCode.catalogMismatch,
        file.at('sizeBytes'),
        'The catalog says $size bytes, but "$path" has ${bytes.length}.',
      );
    }
    final expected = sha256.convert(bytes).toString();
    if (hash != null && _sha256Pattern.hasMatch(hash) && hash != expected) {
      sink.error(
        IssueCode.catalogMismatch,
        file.at('sha256'),
        'The SHA-256 of "$path" is $expected.',
      );
    }
  }
  final missing = actual.difference(listed);
  final extra = listed.difference(actual);
  if (missing.isNotEmpty || extra.isNotEmpty) {
    sink.error(
      IssueCode.catalogMismatch,
      entry.at('files'),
      [
        if (missing.isNotEmpty) 'Not listed: ${missing.join(', ')}.',
        if (extra.isNotEmpty) 'Not in the module: ${extra.join(', ')}.',
      ].join(' '),
    );
  }
}

void _checkRules(ContentSource source, List<ValidationIssue> issues) {
  final sink = IssueSink(rulesFile, issues);
  if (!source.fileExists(rulesFile)) {
    sink.error(IssueCode.missingFile, '', 'The game rules do not exist.');
    return;
  }
  final map = parseJsonObject(source.readString(rulesFile), sink);
  if (map == null) return;
  final rules = JsonObject(sink, '', map, 'rules');
  final schemaVersion = rules.integer('schemaVersion');
  if (schemaVersion != null && schemaVersion != supportedSchemaVersion) {
    sink.error(
      IssueCode.unsupportedSchemaVersion,
      rules.at('schemaVersion'),
      'This validator knows schema version $supportedSchemaVersion, '
      'not $schemaVersion.',
    );
  }
  void range(String key, int min, [int? max]) {
    final value = rules.integer(key);
    if (value == null) return;
    if (value < min || (max != null && value > max)) {
      sink.error(
        IssueCode.invalidValue,
        rules.at(key),
        '"$key" must be ${max == null ? 'at least $min' : '$min to $max'}.',
      );
    }
  }

  range('passingPercent', 1, 100);
  range('pointsPerCompletedLesson', 0);
  range('pointsPerCorrectAnswer', 0);
  range('pointsPerLevel', 1);
}
