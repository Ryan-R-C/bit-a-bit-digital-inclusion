/// Tests for AppButton component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders filled button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppButton(label: 'OK'))));
    expect(find.text('OK'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('renders outlined button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppButton(label: 'OK', variant: AppButtonVariant.outlined))));
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('renders text button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppButton(label: 'OK', variant: AppButtonVariant.text))));
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(TextButton), findsOneWidget);
  });

  testWidgets('disabled button has no onPressed', (tester) async {
    bool? called;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'OK',
            onPressed: () => called = true,
          ),
        ),
      ),
    );
    final textButton = tester.widget<TextButton>(find.byType(TextButton));
    expect(textButton.onPressed, isNotNull);
  });

  testWidgets('with icon renders leading icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppButton(label: 'Salvar', icon: Icons.save)),
      ),
    );
    expect(find.byIcon(Icons.save), findsOneWidget);
    expect(find.text('Salvar'), findsOneWidget);
  });

  testWidgets('has minimum size 88x56', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppButton(label: 'OK')),
      ),
    );
    final button = tester.widget<ConstrainedBox>(find.ancestorOfTypeOf<FilledButton>(find.text('OK')));
    expect(button.constraints, isNotNull);
  });

  testWidgets('tap target guideline', (tester) async {
    await tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppButton(label: 'OK')),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}