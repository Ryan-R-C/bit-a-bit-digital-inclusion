import 'package:app/features/lessons/presentation/simplified_reading.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lessons/module_test_support.dart' as device;

/// What the screen goldens of students and teachers share.
///
/// Each screen is drawn in the light and dark themes and with the text at
/// 200%, on the logical width of an entry-level Android phone (rule 3 of
/// CLAUDE.md).

typedef Variant = ({bool dark, double scale});

const _variants = {
  'light': (dark: false, scale: 1.0),
  'dark': (dark: true, scale: 1.0),
  'light_200': (dark: false, scale: 2.0),
};

/// Logical size of an entry-level Android phone.
const _phone = Size(360, 800);

/// At 200% the screen is twice as tall, so the golden also shows what the
/// student reaches by scrolling (review of #26: at 360x800 the button of the
/// entry screen fell below the image).
const _tallPhone = Size(360, 1600);

const _golden = ValueKey('golden');

/// One test per screen and variant. Each golden first checks that the layout
/// threw nothing (no overflow).
void runGoldens(
  Map<String, Future<void> Function(WidgetTester, Variant)> screens,
) {
  for (final MapEntry(key: screen, value: pump) in screens.entries) {
    for (final MapEntry(key: name, value: variant) in _variants.entries) {
      testWidgets('$screen $name', (tester) async {
        await pump(tester, variant);
        expect(tester.takeException(), isNull, reason: 'layout overflow');
        await expectLater(
          find.byKey(_golden),
          matchesGoldenFile('goldens/${screen}_$name.png'),
        );
      });
    }
  }
}

Future<void> pumpGolden(
  WidgetTester tester,
  Widget home,
  List<Override> overrides,
  Variant variant,
) async {
  tester.view
    ..physicalSize = variant.scale > 1 ? _tallPhone : _phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        readingPreferenceStoreProvider.overrideWith(
          (ref) async => _ReadingOff(),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: variant.dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => RepaintBoundary(
          key: _golden,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: variant.scale,
            maxScaleFactor: variant.scale,
            child: child!,
          ),
        ),
        home: home,
      ),
    ),
  );
  await device.settle(tester);
}

/// Makes the screen as tall as its page, so the golden shows everything that
/// is reached by scrolling and nothing hides below the image.
Future<void> showWholePage(WidgetTester tester) async {
  final page = find
      .descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      )
      .first;
  final hidden = tester.state<ScrollableState>(page).position.maxScrollExtent;
  if (hidden == 0) return;
  final size = tester.view.physicalSize;
  tester.view.physicalSize = Size(size.width, size.height + hidden.ceil());
  await tester.pumpAndSettle();
  expect(tester.state<ScrollableState>(page).position.maxScrollExtent, 0);
}

final class _ReadingOff implements ReadingPreferenceStore {
  @override
  Future<bool> loadSimplified() async => false;

  @override
  Future<void> saveSimplified(bool on) async {}
}
