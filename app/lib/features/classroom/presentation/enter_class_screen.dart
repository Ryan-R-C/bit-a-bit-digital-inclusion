import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/classroom_gateway.dart';
import '../data/teacher_gateway.dart';
import 'problem_message.dart';
import 'session.dart';
import 'teacher_sign_in_screen.dart';

/// Why a device with a student is asking for the code again.
const _removedNotice =
    'Você não está mais nesta turma neste aparelho. Para continuar, entre de '
    'novo com o código da turma.';

/// Screen 01 of the sketch: class code and nickname, nothing else (RN-01,
/// RN-02, RN-50).
class EnterClassScreen extends ConsumerStatefulWidget {
  const EnterClassScreen({super.key});

  @override
  ConsumerState<EnterClassScreen> createState() => _EnterClassScreenState();
}

class _EnterClassScreenState extends ConsumerState<EnterClassScreen> {
  final _code = TextEditingController();
  final _nickname = TextEditingController();
  final _codeFocus = FocusNode();
  final _nicknameFocus = FocusNode();
  String? _codeError;
  String? _nicknameError;
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _nickname.dispose();
    _codeFocus.dispose();
    _nicknameFocus.dispose();
    super.dispose();
  }

  static String _nicknameMessage(NicknameError error) => switch (error) {
    NicknameError.tooShort => 'O apelido precisa ter pelo menos 2 caracteres.',
    NicknameError.tooLong => 'O apelido pode ter no máximo 20 caracteres.',
    NicknameError.spaceAtEnds =>
      'Tire os espaços do começo e do fim do apelido.',
    NicknameError.invalidCharacters =>
      'Use só letras, números e espaço no apelido.',
  };

  static String _problemMessage(JoinResult result) => switch (result) {
    ClassNotFound() =>
      'Não achamos uma turma com esse código, ou a turma já terminou. '
          'Confira o código com o seu professor.',
    NicknameTaken() =>
      'Já existe alguém com esse apelido na turma. Se você trocou de '
          'celular, peça ao professor para liberar a troca. Se não, '
          'escolha outro apelido.',
    TooManyAttempts() => 'Muitas tentativas. Espere um pouco e tente de novo.',
    Joined() => '',
  };

  Future<void> _submit() async {
    final code = ClassCode.tryParse(_code.text);
    final nicknameText = composeLatinAccents(_nickname.text);
    final nicknameError = Nickname.validate(nicknameText);
    setState(() {
      _problem = null;
      _codeError = code == null
          ? 'O código tem 6 letras e números, como ABC-234.'
          : null;
      _nicknameError = nicknameError == null
          ? null
          : _nicknameMessage(nicknameError);
    });
    // Focus on the first field with an error, so screen readers read the
    // error and the keyboard lands where the fix goes.
    if (code == null) {
      _codeFocus.requestFocus();
      return;
    }
    if (nicknameError != null) {
      _nicknameFocus.requestFocus();
      return;
    }

    setState(() => _busy = true);
    try {
      final JoinResult result;
      try {
        result = await ref
            .read(classroomGatewayProvider)
            .join(code, Nickname(nicknameText));
      } on Exception catch (error) {
        debugPrint('Could not join the class: $error');
        if (mounted) setState(() => _problem = connectionProblem);
        return;
      }
      if (!mounted) return;
      switch (result) {
        case Joined(:final student):
          await ref.read(sessionProvider.notifier).joined(student);
        default:
          setState(() => _problem = _problemMessage(result));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final problem = _problem;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SpaceTokens.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ref.watch(removedFromClassProvider)) ...[
                    const ProblemMessage(_removedNotice),
                    const SizedBox(height: SpaceTokens.lg),
                  ],
                  Semantics(
                    header: true,
                    child: Text(
                      'Entrar na turma',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.xs),
                  Text(
                    'Use o código que o seu professor mostrou e escolha um '
                    'apelido.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  AppTextField(
                    labelText: 'Código da turma',
                    hintText: 'ABC-234',
                    helperText:
                        '6 letras e números, como o professor mostrou. '
                        'Pode digitar com ou sem o hífen, em maiúsculas ou '
                        'minúsculas.',
                    errorText: _codeError,
                    controller: _code,
                    focusNode: _codeFocus,
                    maxLength: 7,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: !_busy,
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  AppTextField(
                    labelText: 'Seu apelido',
                    hintText: 'Lua',
                    helperText:
                        'Não use seu nome completo. Só o professor vê o '
                        'apelido.',
                    errorText: _nicknameError,
                    controller: _nickname,
                    focusNode: _nicknameFocus,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: !_busy,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  if (problem != null) ...[
                    ProblemMessage(problem),
                    const SizedBox(height: SpaceTokens.md),
                  ],
                  AppButton(label: 'Entrar', onPressed: _busy ? null : _submit),
                  const SizedBox(height: SpaceTokens.lg),
                  Text(
                    'Não pedimos e-mail, telefone, foto nem data de '
                    'nascimento.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: SpaceTokens.xs),
                  Text(
                    'Trocou de celular? Peça ao professor para liberar a '
                    'troca e entre com o mesmo apelido.',
                    style: theme.textTheme.bodySmall,
                  ),
                  // Teachers have accounts only where there is a server.
                  if (ref.watch(teacherGatewayProvider) != null) ...[
                    const SizedBox(height: SpaceTokens.md),
                    AppButton(
                      label: 'Sou professor',
                      variant: AppButtonVariant.text,
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) =>
                                    const TeacherSignInScreen(),
                              ),
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
