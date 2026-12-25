import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/shell/app_shell.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'empty_device.dart';
import 'teacher_fakes.dart';

/// Pumps the app's shell (or [home]) on a device with nothing downloaded.
/// A null [teacher] is a build without a Supabase project.
Future<void> pumpShell(
  WidgetTester tester, {
  required TeacherGateway? teacher,
  MemoryStudentStore? store,
  ThemeData? theme,
  double textScale = 1,
  Widget home = const AppShell(),
  bool settle = true,
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        teacherGatewayProvider.overrideWithValue(teacher),
        studentStoreProvider.overrideWith(
          (ref) async => store ?? MemoryStudentStore(),
        ),
        ...emptyDeviceOverrides(),
        ...overrides,
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}
