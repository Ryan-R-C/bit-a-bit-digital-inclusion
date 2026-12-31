@Tags(['golden'])
library;

import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/catalog_modules.dart';
import 'package:app/features/classroom/presentation/class_code_screen.dart';
import 'package:app/features/classroom/presentation/class_dates.dart';
import 'package:app/features/classroom/presentation/class_modules_screen.dart';
import 'package:app/features/classroom/presentation/class_screen.dart';
import 'package:app/features/classroom/presentation/create_class_screen.dart';
import 'package:app/features/classroom/presentation/teacher_home_screen.dart';
import 'package:app/features/classroom/presentation/teacher_sign_in_screen.dart';
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/teacher_fakes.dart';
import 'golden_support.dart';

/// The teacher screens, their dialogs and the empty and offline home. Each
/// screen image is as tall as its page, so nothing that is reached by
/// scrolling is left out (see `golden_support.dart`).
///
/// Update with `flutter test --update-goldens test/golden` and look at the
/// images before committing.
void main() {
  runGoldens({
    'teacher_sign_in': (tester, variant) =>
        _pumpTeacher(tester, const TeacherSignInScreen(), variant),
    'teacher_home': (tester, variant) =>
        _pumpTeacher(tester, const TeacherHomeScreen(), variant),
    'create_class': (tester, variant) async {
      await _pumpTeacher(tester, const CreateClassScreen(), variant);
      await tester.enterText(find.byType(TextField), '2º B');
      await tester.tap(find.text('História da Internet'));
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await showWholePage(tester);
    },
    'class_code': (tester, variant) =>
        _pumpTeacher(tester, ClassCodeScreen(_morningClass), variant),
    'class': (tester, variant) =>
        _pumpTeacher(tester, ClassScreen(_morningClass), variant),
    'class_modules': (tester, variant) =>
        _pumpTeacher(tester, ClassModulesScreen(_morningClass), variant),
    'teacher_home_empty': (tester, variant) => _pumpTeacher(
      tester,
      const TeacherHomeScreen(),
      variant,
      arrange: (gateway) => gateway.list = [],
    ),
    'teacher_home_offline': (tester, variant) => _pumpTeacher(
      tester,
      const TeacherHomeScreen(),
      variant,
      arrange: (gateway) => gateway.classesFailure = Exception('offline'),
    ),
    'student_options': _openOptions,
    'remove_student': (tester, variant) async {
      await _openOptions(tester, variant);
      await _tap(tester, find.text('Remover da turma'));
    },
    'delete_class': (tester, variant) async {
      await _pumpTeacher(tester, ClassScreen(_morningClass), variant);
      await _tap(tester, find.text('Apagar turma'));
    },
    // The calendar; with the text at 200%, the text entry.
    'date_picker': (tester, variant) async {
      await _pumpTeacher(tester, const CreateClassScreen(), variant);
      await _tap(tester, find.text('Escolher data'));
    },
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openOptions(WidgetTester tester, Variant variant) async {
  await _pumpTeacher(tester, ClassScreen(_morningClass), variant);
  await _tap(tester, find.byTooltip('Opções de Girassol'));
}

/// Pumps a teacher screen with a signed-in account, two classes and a catalog
/// of modules.
Future<void> _pumpTeacher(
  WidgetTester tester,
  Widget home,
  Variant variant, {
  void Function(FakeTeacherGateway gateway)? arrange,
}) async {
  final gateway = FakeTeacherGateway()
    ..hasTeacherSession = true
    ..list = [_morningClass, _afternoonClass]
    ..warnings = {_morningClass.id: 7}
    ..studentsByClass = {
      _morningClass.id: const [
        StudentSummary(id: 's1', nickname: 'Cometa', completedLessons: 0),
        StudentSummary(id: 's2', nickname: 'Girassol', completedLessons: 1),
        StudentSummary(id: 's3', nickname: 'Pixel', completedLessons: 5),
      ],
    };
  arrange?.call(gateway);
  await pumpGolden(tester, home, [
    teacherGatewayProvider.overrideWithValue(gateway),
    studentStoreProvider.overrideWith((ref) async => MemoryStudentStore()),
    catalogModulesProvider.overrideWith((ref) async => _modules),
    // The picker marks today: 12:00 in São Paulo, 25/12/2026.
    classClockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 25, 15)),
  ], variant);
  await showWholePage(tester);
}

/// A class about to be deleted, with a name long enough to wrap.
final _morningClass = TeacherClass(
  id: 'c1',
  name: '1º ano A, turma da manhã',
  code: ClassCode('ABC234'),
  endsOn: DateTime(2027, 2, 5),
  moduleIds: const ['arquitetura-de-computadores', 'seguranca-e-golpes'],
);

final _afternoonClass = TeacherClass(
  id: 'c2',
  name: '2º B',
  code: ClassCode('XYZ789'),
  endsOn: DateTime(2027, 12, 18),
  moduleIds: const [],
);

/// Titles of real modules; the screens only read the id and the title.
const _modules = [
  CatalogEntry(
    id: 'arquitetura-de-computadores',
    title: 'Arquitetura de Computadores',
    version: 1,
    sizeBytes: 1,
    files: [],
  ),
  CatalogEntry(
    id: 'historia-da-internet',
    title: 'História da Internet',
    version: 1,
    sizeBytes: 1,
    files: [],
  ),
  CatalogEntry(
    id: 'seguranca-e-golpes',
    title: 'Segurança Digital e Golpes',
    version: 1,
    sizeBytes: 1,
    files: [],
  ),
];
