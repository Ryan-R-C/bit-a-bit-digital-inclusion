import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

void main() {
  group('Botão', () {
    testWidgets('estados principais renderizam corretamente', (WidgetTester tester) async {
      // Build principal
      await tester.pumpWidget(
        const MaterialApp(home: Button(onPressed: null, child: Text('OK'), state: ButtonState.principal)),
      );
      expect(find.byType(Button), findsOneWidget);

      // Build secundário
      await tester.pumpWidget(
        const MaterialApp(home: Button(onPressed: null, child: Text('OK'), state: ButtonState.secundario)),
      );
      expect(find.byType(Button), findsOneWidget);

      // Build texto
      await tester.pumpWidget(
        const MaterialApp(home: Button(onPressed: null, child: Text('OK'), state: ButtonState.texto)),
      );
      expect(find.byType(Button), findsOneWidget);
    });

    testWidgets('botão renderiza com texto', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Button(onPressed: null, child: Text('OK'))),
      );
      expect(find.text('OK'), findsOneWidget);
    });
  });
}