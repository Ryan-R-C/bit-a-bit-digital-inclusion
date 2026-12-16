/// Tests for AppTextField component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders with label', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppTextField(labelText: 'Campo teste'))));
    expect(find.text('Campo teste'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('renders disabled when enabled false', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppTextField(labelText: 'Campo bloqueado', enabled: false))));
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.enabled, isFalse);
  });

  testWidgets('renders error text', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppTextField(labelText: 'Campo', errorText: 'Campo obrigatório'))));
    expect(find.text('Campo obrigatório'), findsOneWidget);
  });

  testWidgets('renders hint text', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppTextField(labelText: 'Campo', hintText: 'Digite algo'))));
    expect(find.text('Digite algo'), findsOneWidget);
  });

  testWidgets('tappable guideline', (tester) async {
    await tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppTextField(labelText: 'Campo'))));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}