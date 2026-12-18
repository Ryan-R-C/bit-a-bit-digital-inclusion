import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../components/app_answer_option.dart';
import '../components/app_button.dart';
import '../components/app_feedback_panel.dart';
import '../components/app_lesson_card.dart';
import '../components/app_medal.dart';
import '../components/app_module_card.dart';
import '../components/app_navigation_bar.dart';
import '../components/app_progress_bar.dart';
import '../components/app_text_field.dart';
import '../generated/tokens.g.dart';

/// A component of the catalog, with all its states.
final class CatalogSection {
  /// Creates a [CatalogSection].
  const CatalogSection(this.id, this.title, this.builder);

  /// File-safe identifier (used by the golden tests).
  final String id;

  /// Heading shown in the catalog.
  final String title;

  /// Builds every state of the component.
  final WidgetBuilder builder;
}

void _noop() {}

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (final (index, child) in children.indexed) ...[
      if (index > 0) const SizedBox(height: SpaceTokens.md),
      child,
    ],
  ],
);

/// Every component of the design system in every state. The texts are
/// placeholders for the catalog, not lesson content.
final List<CatalogSection> catalogSections = [
  CatalogSection(
    'button',
    'Botão',
    (context) => _column([
      for (final variant in AppButtonVariant.values) ...[
        AppButton(label: 'Continuar', variant: variant, onPressed: _noop),
        AppButton(label: 'Continuar', variant: variant, onPressed: null),
      ],
      const AppButton(
        label: 'Baixar módulo',
        icon: Icons.download,
        onPressed: _noop,
      ),
    ]),
  ),
  CatalogSection(
    'answer_option',
    'Opção de resposta',
    (context) => _column([
      for (final state in AnswerOptionState.values)
        AppAnswerOption(
          label: 'Opção de exemplo',
          state: state,
          onPressed: _noop,
        ),
    ]),
  ),
  CatalogSection(
    'text_field',
    'Campo de texto',
    (context) => _column([
      const AppTextField(
        labelText: 'Código da turma',
        hintText: 'ABC-234',
        helperText: 'Peça o código ao seu professor.',
      ),
      const AppTextField(
        labelText: 'Apelido',
        helperText: 'Não use seu nome completo.',
        errorText: 'Escolha um apelido de 3 a 20 letras.',
      ),
      const AppTextField(labelText: 'Apelido', enabled: false),
    ]),
  ),
  CatalogSection(
    'feedback_panel',
    'Painel de retorno',
    (context) => _column([
      const AppFeedbackPanel(
        kind: AppFeedbackPanelKind.correct,
        message: 'Texto de exemplo da explicação.',
      ),
      const AppFeedbackPanel(
        kind: AppFeedbackPanelKind.notYet,
        message: 'Texto de exemplo da explicação.',
      ),
    ]),
  ),
  CatalogSection(
    'progress_bar',
    'Barra de progresso',
    (context) => _column([
      const AppProgressBar(value: 0, label: 'Progresso do módulo'),
      const AppProgressBar(value: 0.4, label: 'Progresso do módulo'),
      const AppProgressBar(value: 1),
    ]),
  ),
  CatalogSection(
    'medal',
    'Medalha',
    (context) => Wrap(
      spacing: SpaceTokens.sm,
      runSpacing: SpaceTokens.sm,
      children: [
        for (final kind in MedalKind.values)
          for (final state in MedalState.values)
            AppMedal(kind: kind, state: state),
      ],
    ),
  ),
  CatalogSection(
    'module_card',
    'Cartão de módulo',
    (context) => _column([
      const AppModuleCard(
        title: 'Módulo de exemplo',
        subtitle: '3 lições · 4,2 MB',
        state: ModuleCardState.notDownloaded,
        onTap: _noop,
      ),
      const AppModuleCard(
        title: 'Módulo de exemplo',
        state: ModuleCardState.inProgress,
        progress: 0.4,
        onTap: _noop,
      ),
      const AppModuleCard(
        title: 'Módulo de exemplo',
        state: ModuleCardState.done,
        onTap: _noop,
      ),
    ]),
  ),
  CatalogSection(
    'lesson_card',
    'Cartão de lição',
    (context) => _column([
      for (final state in LessonCardState.values)
        AppLessonCard(
          title: 'Lição de exemplo',
          subtitle: 'Lição 1',
          state: state,
          onTap: _noop,
        ),
    ]),
  ),
  CatalogSection(
    'navigation_bar',
    'Barra de navegação',
    (context) =>
        AppNavigationBar(currentIndex: 0, onDestinationSelected: (_) {}),
  ),
];

/// Development page with every component, switching theme and text scale.
/// The app shows it only in debug builds.
class DesignCatalogPage extends StatefulWidget {
  /// Creates a [DesignCatalogPage].
  const DesignCatalogPage({super.key});

  @override
  State<DesignCatalogPage> createState() => _DesignCatalogPageState();
}

class _DesignCatalogPageState extends State<DesignCatalogPage> {
  bool _dark = false;
  bool _largeText = false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Theme(
      data: _dark ? AppTheme.dark() : AppTheme.light(),
      child: MediaQuery(
        data: media.copyWith(
          textScaler: _largeText
              ? const TextScaler.linear(2)
              : media.textScaler,
        ),
        child: Builder(
          builder: (context) {
            final textTheme = Theme.of(context).textTheme;
            return Scaffold(
              appBar: AppBar(title: const Text('Catálogo de componentes')),
              body: ListView(
                padding: const EdgeInsets.all(SpaceTokens.md),
                children: [
                  SwitchListTile(
                    title: const Text('Tema escuro'),
                    value: _dark,
                    onChanged: (value) => setState(() => _dark = value),
                  ),
                  SwitchListTile(
                    title: const Text('Texto a 200%'),
                    value: _largeText,
                    onChanged: (value) => setState(() => _largeText = value),
                  ),
                  for (final section in catalogSections) ...[
                    const SizedBox(height: SpaceTokens.lg),
                    Semantics(
                      header: true,
                      child: Text(section.title, style: textTheme.titleLarge),
                    ),
                    const SizedBox(height: SpaceTokens.sm),
                    section.builder(context),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
