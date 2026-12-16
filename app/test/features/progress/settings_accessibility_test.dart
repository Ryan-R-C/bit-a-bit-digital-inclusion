import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Accessibility tests for settings screen (Etapa 12).
void main() {
  group('SettingsScreen accessibility', () {
    testWidgets('has semantic settings options', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: SettingsScreen(),
      ));

      expect(find.byType(ListTile), findsWidgets);
      expect(find.textContaining('Configurações'), findsWidgets);
    });

    testWidgets('theme toggle is accessible', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: SettingsScreen(),
      ));

      // Find theme toggle switch
      expect(find.byType(Switch), findsWidgets);
    });

    testWidgets('supports all text scales', (tester) async {
      for (double scale in [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaleFactor: scale),
                child: child!,
              );
            },
            home: const SettingsScreen(),
          ),
        );

        expect(find.byType(SettingsScreen), findsOneWidget);
      }
    });
  });
}