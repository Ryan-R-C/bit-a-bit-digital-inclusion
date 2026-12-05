import 'issue.dart';
import 'json_object.dart';
import 'limits.dart';
import 'module_validator.dart';
import 'source.dart';

const catalogFile = 'catalog.json';
const modulesDir = 'modules';

/// Validates a content root: `catalog.json` and every module in `modules/`.
///
/// The catalog is how the app learns that a module changed: it lists each
/// module's id, version and size, and the app downloads a module again
/// when the catalog version is greater than the one it has (RN-06, RN-33).
ValidationReport validateContent(ContentSource source) {
  final issues = <ValidationIssue>[];
  final sink = IssueSink(catalogFile, issues);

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
    }
  }

  for (final id in moduleIds.difference(listed)) {
    final dir = '$modulesDir/$id';
    issues
      ..add(
        ValidationIssue(
          Severity.error,
          IssueCode.notInCatalog,
          dir,
          'The module is not listed in $catalogFile, so the app never sees it.',
        ),
      )
      ..addAll(checkModule(source, dir).issues);
  }
  return ValidationReport(issues);
}
