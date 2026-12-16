/// Tests for AppProgressBar component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders with percentage', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppProgressBar(value: 0.5))));
    expect(find.text('50%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('respects value bounds', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppProgressBar(value: 0.25))));
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('renders with custom label', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppProgressBar(value: 0.5, label: 'Carregando'))));
    expect(find.text('Carregando'), findsOneWidget);
  });

  testWidgets('hides percentage when showPercentage false', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppProgressBar(value: 0.5, showPercentage: false))));
    expect(find.text('50%'), findsNothing);
    expect(find.text('Carregando'), findsNothing);
  });

  testWidgets('shows label only', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppProgressBar(value: 0.5, label: 'Carregando', showPercentage: false))));
    expect(find.text('Carregando'), findsOneWidget);
  });
}