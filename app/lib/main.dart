import 'package:app/app.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  registerDesignSystemLicenses();
  runApp(const ProviderScope(child: App()));
}
