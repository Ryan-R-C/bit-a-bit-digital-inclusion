import 'dart:io';

import 'content_validator.dart';
import 'source.dart';

/// `dart run content:validate <content-dir>`. Returns the exit code:
/// 0 without errors, 1 with errors and 64 for a usage error.
int runValidateCommand(List<String> args, StringSink out) {
  if (args.length != 1) {
    out.writeln('Usage: dart run content:validate <content-dir>');
    out.writeln('Validates catalog.json and every module in modules/.');
    return 64;
  }
  final root = args.single;
  if (!Directory(root).existsSync()) {
    out.writeln('Directory not found: $root');
    return 64;
  }
  final report = validateContent(DirectorySource(root));
  out.writeln(report.format());
  return report.isValid ? 0 : 1;
}
