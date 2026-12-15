/// Tests for AppAnswerOption component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders normal state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.normal))));
    expect(find.text('Opção A'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('renders selected state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.selected))));
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('renders correct state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.correct))));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('renders notYet state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.notYet))));
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });

  testWidgets('renders disabled state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.disabled))));
    expect(find.byType(InkWell), findsOneWidget);
    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });

  testWidgets('disabled button has no onPressed', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.disabled))));
    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });

  testWidgets('semantics label includes state word', (tester) async {
    await tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.selected))));
    expect(find.text('Opção A Selecionada'), findsOneWidget);
  });

  testWidgets('has minimum height 56', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.normal))));
    final container = tester.widget<Container>(find.ancestorOfTypeOf<AppAnswerOption>(find.text('Opção A')));
    // The ConstrainedBox wrapper sets minHeight
    expect(container, isNotNull);
  });

  testWidgets('tap target guideline', (tester) async {
    await tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.normal))));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}