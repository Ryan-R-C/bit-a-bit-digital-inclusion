enum Severity { error, warning }

/// Stable codes, so tests and tools do not depend on message wording.
enum IssueCode {
  invalidJson,
  missingFile,
  missingField,
  wrongType,
  unknownField,
  invalidValue,
  invalidId,
  idMismatch,
  invalidPath,
  invalidDate,
  unsupportedSchemaVersion,
  invalidVersion,
  duplicateId,
  unknownReference,
  unlistedFile,
  unusedFile,
  emptyList,
  emptyText,
  textTooLong,
  noBnccSkills,
  tooFewOptions,
  correctOptionCount,
  answerWordUnavailable,
  imageFormat,
  fileTooLarge,
  moduleTooLarge,
  audioMissing,
  audioFormat,
  audioBitrate,
  notValidatedByTeacher,
  catalogMismatch,
  notInCatalog,
  draftInCatalog,
  unpublishedDraft,
  aiNotReviewed,
}

class ValidationIssue {
  const ValidationIssue(this.severity, this.code, this.location, this.message);

  final Severity severity;
  final IssueCode code;

  /// A file path, optionally followed by `#` and a JSON pointer, such as
  /// `modules/a/lessons/b.json#/questions/0/options`.
  final String location;
  final String message;

  @override
  String toString() => '${severity.name} [${code.name}] $location: $message';
}

class ValidationReport {
  ValidationReport(Iterable<ValidationIssue> issues)
      : issues = List.unmodifiable(issues);

  final List<ValidationIssue> issues;

  Iterable<ValidationIssue> get errors =>
      issues.where((issue) => issue.severity == Severity.error);

  Iterable<ValidationIssue> get warnings =>
      issues.where((issue) => issue.severity == Severity.warning);

  bool get isValid => errors.isEmpty;

  String format() {
    final lines = [
      for (final issue in [...errors, ...warnings]) issue.toString(),
      '${errors.length} errors, ${warnings.length} warnings',
    ];
    return lines.join('\n');
  }
}

/// Collects issues while one file is being read.
class IssueSink {
  IssueSink(this.file, this.issues);

  final String file;
  final List<ValidationIssue> issues;

  String locate(String pointer) => pointer.isEmpty ? file : '$file#$pointer';

  void error(IssueCode code, String pointer, String message) => issues.add(
        ValidationIssue(Severity.error, code, locate(pointer), message),
      );

  void warning(IssueCode code, String pointer, String message) => issues.add(
        ValidationIssue(Severity.warning, code, locate(pointer), message),
      );
}
