import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../classroom/presentation/student_sign_out.dart';
import '../data/data_providers.dart';
import 'progress_notifier.dart';
import 'trail_download.dart';
import 'trail_model.dart';
import 'trail_module_tile.dart';

/// The Trilha tab: level and points on top, overall progress, then the
/// modules of the catalog (screens 02 and 10 of the sketch).
class TrailScreen extends ConsumerStatefulWidget {
  const TrailScreen({super.key});

  @override
  ConsumerState<TrailScreen> createState() => _TrailScreenState();
}

class _TrailScreenState extends ConsumerState<TrailScreen> {
  String? _refreshError;
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final error = await ref
        .read(trailDownloadsProvider.notifier)
        .refreshCatalog();
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      _refreshError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final modules = ref.watch(trailModulesProvider);
    final progress = ref.watch(progressProvider);
    final rules = ref.watch(gameRulesProvider).value;
    final canDownload = ref.watch(moduleDownloaderProvider).value != null;
    final canRefresh = ref.watch(contentUpdaterProvider).value != null;
    final theme = Theme.of(context);

    Widget body;
    if (modules.hasError || progress.hasError) {
      body = const _Message(
        'Não foi possível abrir os módulos deste aparelho. '
        'Feche o app e abra de novo.',
      );
    } else if (!modules.hasValue || !progress.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final items = modules.requireValue;
      final student = progress.requireValue;
      final installed = [
        for (final item in items)
          if (item.module != null) item.module!,
      ];
      body = RefreshIndicator(
        onRefresh: _refresh,
        notificationPredicate: (_) => canRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(SpaceTokens.md),
          children: [
            _Summary(
              progress: student,
              rules: rules,
              completion: trailCompletion(installed, student),
            ),
            const SizedBox(height: SpaceTokens.md),
            Semantics(
              header: true,
              child: Text('Módulos', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: SpaceTokens.xs),
            if (canRefresh) ...[
              AppButton(
                label: _refreshing ? 'Procurando…' : 'Procurar módulos novos',
                icon: Icons.sync,
                variant: AppButtonVariant.text,
                onPressed: _refreshing ? null : _refresh,
              ),
              if (_refreshError != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _refreshError!,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              const SizedBox(height: SpaceTokens.xs),
            ],
            if (items.isEmpty)
              Text(
                canRefresh
                    ? 'Ainda não há módulos neste aparelho. Conecte-se à '
                          'internet e toque em "Procurar módulos novos".'
                    : 'Ainda não há módulos neste aparelho e ele não tem '
                          'de onde baixar.',
                style: theme.textTheme.bodyLarge,
              ),
            if (!canDownload && items.any((item) => !item.isInstalled)) ...[
              Text(
                'Este aparelho não tem de onde baixar os módulos.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: SpaceTokens.xs),
            ],
            for (final item in items) ...[
              TrailModuleTile(
                item: item,
                progress: student,
                canDownload: canDownload,
              ),
              const SizedBox(height: SpaceTokens.md),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trilha'),
        actions: const [StudentSignOutButton()],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(SpaceTokens.md),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// Level, points and overall progress (decision of 18/12: Progress sits at
/// the top of the Trilha).
class _Summary extends StatelessWidget {
  const _Summary({
    required this.progress,
    required this.rules,
    required this.completion,
  });

  final StudentProgress progress;
  final GameRules? rules;
  final Completion completion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rules = this.rules;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rules != null) ..._level(theme, rules),
        AppProgressBar(
          value: completion.fraction,
          label:
              'Progresso geral: ${completion.completed} de ${completion.total} '
              'lições concluídas',
        ),
      ],
    );
  }

  List<Widget> _level(ThemeData theme, GameRules rules) {
    final points = totalPoints(progress, rules);
    final level = levelFor(points, rules);
    final inLevel = points % rules.pointsPerLevel;
    final missing = rules.pointsPerLevel - inLevel;
    return [
      Semantics(
        container: true,
        child: Text(
          'Nível $level · $points pontos',
          style: theme.textTheme.headlineSmall,
        ),
      ),
      const SizedBox(height: SpaceTokens.xs),
      AppProgressBar(
        value: inLevel / rules.pointsPerLevel,
        label:
            '${missing == 1 ? 'Falta 1 ponto' : 'Faltam $missing pontos'} '
            'para o nível ${level + 1}',
      ),
      const SizedBox(height: SpaceTokens.md),
    ];
  }
}
