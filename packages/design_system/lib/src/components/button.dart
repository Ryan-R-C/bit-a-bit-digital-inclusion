import 'package:flutter/material.dart';

/// States for [Button].
enum ButtonState { principal, secundario, texto, normal, focado, desabilitado }

/// A custom button built from design tokens.
///
/// All states have a minimum touch target of 56 dp. The button respects the
/// current theme's [Theme] and uses [ColorScheme] for colors. The [state]
/// parameter controls the button's appearance; focus state is not tracked
/// automatically (caller should provide the desired state).
class Button extends StatelessWidget {
  const Button({
    required this.onPressed,
    required this.child,
    this.state = ButtonState.normal,
    this.width,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final ButtonState state;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final ColorScheme colors = Theme.of(context).colorScheme;

    // Compute color and label text based on state
    Color bgColor;
    Color fgColor;
    String semanticsLabel;

    switch (state) {
      case ButtonState.principal:
        bgColor = colors.primary;
        fgColor = colors.onPrimary;
        semanticsLabel = 'Botão principal';
        break;
      case ButtonState.secundario:
        bgColor = isLight ? Color(0xFFF2F2F2) : Color(0xFF1E1E1E);
        fgColor = isLight ? Color(0xFF000000) : Color(0xFFFFFFFF);
        semanticsLabel = 'Botão secundário';
        break;
      case ButtonState.texto:
        bgColor = Colors.transparent;
        fgColor = colors.primary;
        semanticsLabel = 'Botão de texto';
        break;
      case ButtonState.normal:
        bgColor = isLight ? colors.surface : Color(0xFF1E1E1E);
        fgColor = isLight ? colors.onSurface : Color(0xFFFFFFFF);
        semanticsLabel = 'Botão';
        break;
      case ButtonState.focado:
        bgColor = colors.surface;
        fgColor = colors.onSurface;
        semanticsLabel = 'Botão em foco';
        break;
      case ButtonState.desabilitado:
        bgColor = colors.surfaceContainer;
        fgColor = colors.onSurfaceVariant;
        semanticsLabel = 'Botão desabilitado';
        break;
    }

    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: semanticsLabel,
        child: Container(
          height: 56, // minimum touch target 56 dp
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}