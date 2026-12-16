/// Tests for AppFeedbackPanel component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders correct feedback', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppFeedbackPanel(kind: AppFeedbackPanelKind.correct, message: 'Acertou!'))));
    expect(find.text('Certo'), findsOneWidget);
    expect(find.text('Acertou!'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('renders notYet feedback', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppFeedbackPanel(kind: AppFeedbackPanelKind.notYet, message: 'Tente novamente'))));
    expect(find.text('Ainda não'), findsOneWidget);
    expect(find.text('Tente novamente'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });

  testWidgets('renders custom title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppFeedbackPanel(kind: AppFeedbackPanelKind.correct, message: 'Msg', title: 'Custom Title'))));
    expect(find.text('Custom Title'), findsOneWidget);
  });
}