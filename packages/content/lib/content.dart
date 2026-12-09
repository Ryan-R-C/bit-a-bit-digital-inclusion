/// Content package format of the app (modules, lessons and questions as
/// versioned data) and its validator. Pure Dart, without Flutter.
library;

export 'src/cli.dart' show runValidateCommand;
export 'src/content_validator.dart'
    show catalogFile, modulesDir, rulesFile, validateContent;
export 'src/fields.dart' show schemaObjectFields;
export 'src/issue.dart';
export 'src/limits.dart';
export 'src/module_validator.dart' show validateModule;
export 'src/source.dart';
