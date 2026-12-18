/// Pure Dart tools for the design tokens in `design/tokens/`: color math
/// (WCAG contrast, color vision deficiency simulation) and the token reader.
///
/// No Flutter import here, so scripts and tests can use it with plain Dart.
library;

export 'src/tokens/color_math.dart';
export 'src/tokens/contrast.dart';
export 'src/tokens/token_codegen.dart';
export 'src/tokens/token_set.dart';
