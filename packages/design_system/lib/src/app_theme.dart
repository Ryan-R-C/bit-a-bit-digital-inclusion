import 'package:material_ui/material_ui.dart';

/// Light and dark themes of the app.
///
/// Provisional: the real tokens (colors, type, spacing) come from the Figma
/// library in etapa 9. Until then the scheme is derived from one seed color.
abstract final class AppTheme {
  static const Color _provisionalSeed = Color(0xFF1B5E8C);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _provisionalSeed,
      brightness: brightness,
    ),
    // Large touch areas on every platform, not only on mobile (rule 2).
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
