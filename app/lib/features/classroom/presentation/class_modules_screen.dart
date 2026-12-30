import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'catalog_modules.dart';
import 'problem_message.dart';

/// The teacher changes the modules a class uses (RN-37). Pops with the
/// updated class once saved.
class ClassModulesScreen extends ConsumerStatefulWidget {
  const ClassModulesScreen(this.teacherClass, {super.key});

  final TeacherClass teacherClass;

  @override
  ConsumerState<ClassModulesScreen> createState() => _ClassModulesScreenState();
}

class _ClassModulesScreenState extends ConsumerState<ClassModulesScreen> {
  late final _chosen = {...widget.teacherClass.moduleIds};
  String? _problem;
  bool _busy = false;

  Future<void> _save(List<String> moduleIds) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    final TeacherClass updated;
    try {
      updated = await ref
          .read(teacherGatewayProvider)!
          .updateModules(widget.teacherClass.id, moduleIds);
    } on Exception catch (error) {
      debugPrint('Could not change the modules: $error');
      if (mounted) {
        setState(() {
          _problem = connectionProblem;
          _busy = false;
        });
      }
      return;
    }
    if (mounted) Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = ref.watch(catalogModulesProvider);
    final modules = catalog.value ?? const <CatalogEntry>[];
    final inCatalog = {for (final module in modules) module.id};
    // A module the class has and this device's catalog does not is listed by
    // its id, so saving never drops it unseen.
    final choices = [
      for (final module in modules) (id: module.id, title: module.title),
      for (final id in widget.teacherClass.moduleIds)
        if (!inCatalog.contains(id)) (id: id, title: id),
    ];
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(SpaceTokens.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Mudar módulos',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.xs),
                    Text(
                      'Turma ${widget.teacherClass.name}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: SpaceTokens.md),
                    if (modules.isNotEmpty)
                      for (final (:id, :title) in choices)
                        ModuleCheckbox(
                          title: title,
                          value: _chosen.contains(id),
                          enabled: !_busy,
                          onChanged: (chosen) => setState(
                            () => chosen ? _chosen.add(id) : _chosen.remove(id),
                          ),
                        )
                    else if (!catalog.isLoading)
                      Text(
                        chooseModulesLater,
                        style: theme.textTheme.bodyLarge,
                      ),
                    const SizedBox(height: SpaceTokens.lg),
                    if (_problem case final problem?) ...[
                      ProblemMessage(problem),
                      const SizedBox(height: SpaceTokens.md),
                    ],
                    if (modules.isNotEmpty) ...[
                      AppButton(
                        label: 'Salvar',
                        onPressed: _busy
                            ? null
                            : () => _save([
                                for (final (:id, title: _) in choices)
                                  if (_chosen.contains(id)) id,
                              ]),
                      ),
                      const SizedBox(height: SpaceTokens.md),
                    ],
                    AppButton(
                      label: 'Voltar sem salvar',
                      variant: AppButtonVariant.text,
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
