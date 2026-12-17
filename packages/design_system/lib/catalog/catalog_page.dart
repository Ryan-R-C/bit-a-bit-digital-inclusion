/// Development catalog for the design system: shows every component × every
/// state in light and dark mode. Only visible in debug mode via flag
/// DESIGNS_CATALOG=true.
///
/// No new dependencies; uses only material_ui and existing app_theme.dart.
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The catalog page shown in debug mode.
///
/// Run with: `flutter run --dart-define=DESIGN_CATALOG=true`
///
/// A `TextScaler.linear` slider runs from 0.8 to 2.0 to test overflow.
/// Each section has a heading and renders every component at each state.
class CatalogPage extends StatefulWidget {
  /// Creates the catalog page.
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  ThemeMode _themeMode = ThemeMode.light;
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Theme(
      data: _themeMode == ThemeMode.light ? AppTheme.light() : AppTheme.dark(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catálogo de Design System'),
          actions: [
            PopupMenuButton<ThemeMode>(
              icon: Icon(
                _themeMode == ThemeMode.light
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onSelected: (mode) => setState(() => _themeMode = mode),
              itemBuilder: (context) => [
                const PopupMenuItem(value: ThemeMode.light, child: Text('Claro')),
                const PopupMenuItem(value: ThemeMode.dark, child: Text('Escuro')),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection('Escala de texto', _buildScaleControls()),
            _buildSection('Botão', _buildButtons()),
            _buildSection('Opção de resposta', _buildAnswerOptions()),
            _buildSection('Campo de texto', _buildTextFields()),
            _buildSection('Painel de feedback', _buildFeedbackPanels()),
            _buildSection('Barra de progresso', _buildProgressBars()),
            _buildSection('Medalha', _buildMedals()),
            _buildSection('Card de módulo', _buildModuleCards()),
            _buildSection('Card de lição', _buildLessonCards()),
            _buildSection('Barra de navegação', _buildNavigationBar()),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child),
        ],
      );

  Widget _buildScaleControls() => Row(
        children: [
          const Text('Escala: '),
          Expanded(
            child: Slider(
              value: _scale,
              min: 0.8,
              max: 2.0,
              divisions: 12,
              label: '${(_scale * 10).round() / 10}x',
              onChanged: (v) => setState(() => _scale = v),
            ),
          ),
          Text('${(_scale * 100).round()}%'),
        ],
      );

  Widget _buildButtons() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Filled'), trailing: AppButton(label: 'OK')),
            const Divider(),
            const ListTile(title: Text('Outlined'), trailing: AppButton(label: 'OK', variant: AppButtonVariant.outlined)),
            const Divider(),
            const ListTile(title: Text('Text'), trailing: AppButton(label: 'OK', variant: AppButtonVariant.text)),
            const Divider(),
            ListTile(
              title: const Text('Com ícone'),
              trailing: AppButton(label: 'Salvar', icon: Icons.save),
            ),
            const Divider(),
            const ListTile(title: Text('Desabilitado'), trailing: AppButton(label: 'OK', onPressed: null)),
          ],
        ),
      );

  Widget _buildAnswerOptions() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Normal')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.normal),
            ),
            const Divider(),
            const ListTile(title: Text('Selecionada')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppAnswerOption(label: 'Opção A', state: AnswerOptionState.selected),
            ),
          ],
        ),
      );

  Widget _buildTextFields() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Preenchível')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppTextField(labelText: 'Campo normal'),
            ),
            const Divider(),
            const ListTile(title: Text('Desabilitado')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppTextField(labelText: 'Campo bloqueado', enabled: false),
            ),
          ],
        ),
      );

  Widget _buildFeedbackPanels() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Certo')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppFeedbackPanel(kind: AppFeedbackPanelKind.correct, message: 'Acertou! Continue assim.'),
            ),
            const Divider(),
            const ListTile(title: Text('Ainda não')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppFeedbackPanel(kind: AppFeedbackPanelKind.notYet, message: 'Faltam alguns itens. Tente novamente'),
            ),
          ],
        ),
      );

  Widget _buildProgressBars() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(title: Text('25%'), trailing: const AppProgressBar(value: 0.25)),
            ListTile(title: Text('50%'), trailing: const AppProgressBar(value: 0.5)),
            ListTile(title: Text('100%'), trailing: const AppProgressBar(value: 1.0)),
          ],
        ),
      );

  Widget _buildMedals() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Conquistada (módulo)', subtitle: Text('Reward / OnReward'))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppMedal(kind: MedalKind.moduleCompleted, state: MedalState.earned),
            ),
            const Divider(),
            const ListTile(title: Text('A conquistar', subtitle: Text('SurfaceContainer / OnSurfaceVariant')),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppMedal(kind: MedalKind.moduleCompleted, state: MedalState.locked),
            ),
          ],
        ),
      );

  Widget _buildModuleCards() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Não baixado'), subtitle: Text('Ainda não baixado')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppModuleCard(title: 'Introdução à Inclusão', state: ModuleCardState.notDownloaded),
            ),
            const Divider(),
            const ListTile(title: Text('Em andamento'), subtitle: Text('45% concluído')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppModuleCard(title: 'Introdução à Inclusão', state: ModuleCardState.inProgress, progress: 0.45),
            ),
            const Divider(),
            const ListTile(title: Text('Concluído'), subtitle: Text('Já consumido')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppModuleCard(title: 'Introdução à Inclusão', state: ModuleCardState.done),
            ),
          ],
        ),
      );

  Widget _buildLessonCards() => TextScaler(
        multiplier: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(title: Text('Disponível'), subtitle: Text('Tap to start')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppLessonCard(title: 'O que é inclusão digital?', state: LessonCardState.available),
            ),
            const Divider(),
            const ListTile(title: Text('Concluída'), subtitle: Text('Já feita')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppLessonCard(title: 'O que é inclusão digital?', state: LessonCardState.done),
            ),
            const Divider(),
            const ListTile(title: Text('Bloqueada'), subtitle: Text('Pré-requisito pendente')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppLessonCard(title: 'O que é inclusão digital?', state: LessonCardState.blocked),
            ),
          ],
        ),
      );

  Widget _buildNavigationBar() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const AppNavigationBar(currentIndex: 0, onDestinationSelected: null),
        ),
      );
}