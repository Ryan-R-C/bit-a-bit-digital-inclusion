import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../lessons/data/data_providers.dart';
import '../data/teacher_gateway.dart';
import 'class_code_screen.dart';
import 'class_dates.dart';
import 'date_picker_localizations.dart';
import 'problem_message.dart';

/// The modules a class may use, from the catalog kept on the device.
final _catalogModulesProvider = FutureProvider.autoDispose<List<CatalogEntry>>(
  (ref) async {
    final index = await ref.watch(moduleIndexProvider.future);
    return (await index.catalog())?.modules ?? const [];
  },
  // Without a catalog the modules are simply chosen later.
  retry: (retryCount, error) => null,
);

/// The longest class name the database accepts.
const _nameLength = 40;

/// The teacher creates a class (RN-37, RN-41). Modules may be left for later
/// (decision of 25/12/2026). Pops with true once the class exists.
class CreateClassScreen extends ConsumerStatefulWidget {
  const CreateClassScreen({super.key});

  @override
  ConsumerState<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends ConsumerState<CreateClassScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final _dateFocus = FocusNode();
  final _modules = <String>{};
  DateTime? _endsOn;
  String? _nameError;
  String? _dateError;
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    _dateFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = saoPauloDay(ref.read(classClockProvider)());
    final first = DateTime(today.year, today.month, today.day + 1);
    final last = lastEndDate(today);
    final chosen = _endsOn;
    final picked = await showDatePicker(
      context: context,
      // No default: the teacher picks the date.
      initialDate:
          chosen == null || chosen.isBefore(first) || chosen.isAfter(last)
          ? null
          : chosen,
      firstDate: first,
      lastDate: last,
      currentDate: today,
      // The calendar cuts its two-digit days with large text, so the date
      // is typed then.
      initialEntryMode: MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3
          ? DatePickerEntryMode.inputOnly
          : DatePickerEntryMode.calendar,
      barrierLabel: 'Fechar',
      builder: (context, child) => Localizations.override(
        context: context,
        delegates: const [datePickerPtBrDelegate],
        // The picker gives its error one line, which cuts it with large text.
        child: Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: const InputDecorationThemeData(
              errorMaxLines: 4,
            ),
          ),
          child: child!,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _endsOn = picked;
      _dateError = null;
    });
  }

  /// Moves focus to the field with an error and brings it on screen.
  void _focus(FocusNode node) {
    node.requestFocus();
    // Fields are enabled again only in the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      node.requestFocus();
      final context = node.context;
      if (context != null) Scrollable.ensureVisible(context, alignment: 0.5);
    });
  }

  Future<void> _submit(List<CatalogEntry> catalog) async {
    final name = _name.text.trim();
    final endsOn = _endsOn;
    setState(() {
      _problem = null;
      _nameError = name.isEmpty ? 'Digite um nome para a turma.' : null;
      _dateError = endsOn == null
          ? 'Escolha a data de término da turma.'
          : null;
    });
    if (name.isEmpty) return _focus(_nameFocus);
    if (endsOn == null) return _focus(_dateFocus);

    setState(() => _busy = true);
    final CreateClassResult result;
    try {
      result = await ref.read(teacherGatewayProvider)!.createClass(
        name,
        endsOn,
        [
          for (final module in catalog)
            if (_modules.contains(module.id)) module.id,
        ],
      );
    } on Exception catch (error) {
      debugPrint('Could not create the class: $error');
      if (mounted) {
        setState(() {
          _problem = connectionProblem;
          _busy = false;
        });
      }
      return;
    }
    if (!mounted) return;
    switch (result) {
      case ClassCreated(:final teacherClass):
        await Navigator.of(context).pushReplacement<void, bool>(
          MaterialPageRoute<void>(
            builder: (context) => ClassCodeScreen(teacherClass),
          ),
          result: true,
        );
      case InvalidClassName():
        setState(() {
          _nameError = 'Use um nome com até $_nameLength caracteres.';
          _busy = false;
        });
        _focus(_nameFocus);
      case InvalidEndDate():
        setState(() {
          _dateError = 'Escolha uma data entre amanhã e daqui a 13 meses.';
          _busy = false;
        });
        _focus(_dateFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = ref.watch(_catalogModulesProvider);
    final modules = catalog.value ?? const <CatalogEntry>[];
    final endsOn = _endsOn;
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
                        'Criar turma',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.lg),
                    AppTextField(
                      labelText: 'Nome da turma',
                      hintText: '1º A',
                      errorText: _nameError,
                      controller: _name,
                      focusNode: _nameFocus,
                      maxLength: _nameLength,
                      buildCounter: _counter,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      enabled: !_busy,
                    ),
                    const SizedBox(height: SpaceTokens.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        'Data de término',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.xs),
                    Text(
                      'A turma e o progresso dos alunos são apagados nessa '
                      'data.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: SpaceTokens.sm),
                    if (endsOn != null) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Termina em ${formatDay(endsOn)}',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(height: SpaceTokens.sm),
                    ],
                    if (_dateError case final error?) ...[
                      ProblemMessage(error),
                      const SizedBox(height: SpaceTokens.sm),
                    ],
                    AppButton(
                      label: endsOn == null ? 'Escolher data' : 'Mudar data',
                      icon: Icons.calendar_today_outlined,
                      variant: AppButtonVariant.outlined,
                      focusNode: _dateFocus,
                      onPressed: _busy ? null : _pickDate,
                    ),
                    const SizedBox(height: SpaceTokens.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        'Módulos da turma',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.xs),
                    if (modules.isNotEmpty) ...[
                      Text(
                        'Opcional. Você pode escolher depois.',
                        style: theme.textTheme.bodyLarge,
                      ),
                      for (final module in modules)
                        CheckboxListTile(
                          title: Text(module.title),
                          value: _modules.contains(module.id),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          enabled: !_busy,
                          onChanged: (chosen) => setState(
                            () => chosen!
                                ? _modules.add(module.id)
                                : _modules.remove(module.id),
                          ),
                        ),
                    ] else if (!catalog.isLoading)
                      Text(
                        'Você pode escolher os módulos depois.',
                        style: theme.textTheme.bodyLarge,
                      ),
                    const SizedBox(height: SpaceTokens.lg),
                    if (_problem case final problem?) ...[
                      ProblemMessage(problem),
                      const SizedBox(height: SpaceTokens.md),
                    ],
                    AppButton(
                      label: 'Criar turma',
                      onPressed: _busy ? null : () => _submit(modules),
                    ),
                    const SizedBox(height: SpaceTokens.md),
                    AppButton(
                      label: 'Voltar para suas turmas',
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

  static Widget _counter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => Text(
    '$currentLength/$maxLength',
    semanticsLabel: '$currentLength de $maxLength caracteres',
    style: Theme.of(context).textTheme.bodySmall,
  );
}
