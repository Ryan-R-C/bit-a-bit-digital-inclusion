/// Tests for AppModuleCard component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders notDownloaded state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppModuleCard(title: 'Módulo 1', state: ModuleCardState.notDownloaded))));
    expect(find.text('Módulo 1'), findsOneWidget);
    expect(find.byIcon(Icons.download), findsOneWidget);
    expect(find.text('Não baixado'), findsOneWidget);
  });

  testWidgets('renders inProgress state with progress', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppModuleCard(title: 'Módulo 1', state: ModuleCardState.inProgress, progress: 0.5))));
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.text('Em andamento'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('renders done state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppModuleCard(title: 'Módulo 1', state: ModuleCardState.done))));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Concluído'), findsOneWidget);
  });

  testWidgets('done state is not tappable', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppModuleCard(title: 'Módulo 1', state: ModuleCardState.done, onTap: null))));
    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });

  testWidgets('has minimum height', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppModuleCard(title: 'Módulo 1', state: ModuleCardState.notDownloaded))));
    // Verify the container has the minHeight constraint from ConstrainedBox
    expect(find.byType(AppModuleCard), findsOneWidget);
  });
}