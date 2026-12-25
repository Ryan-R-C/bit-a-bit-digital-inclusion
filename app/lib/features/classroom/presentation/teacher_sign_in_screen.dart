import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'problem_message.dart';
import 'session.dart';
import 'teacher_session.dart';

/// Teacher sign-in with e-mail and password (RN-36). Accounts are by
/// invitation, so there is no sign-up or password reset here.
class TeacherSignInScreen extends ConsumerStatefulWidget {
  const TeacherSignInScreen({super.key});

  @override
  ConsumerState<TeacherSignInScreen> createState() =>
      _TeacherSignInScreenState();
}

class _TeacherSignInScreenState extends ConsumerState<TeacherSignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  String? _emailError;
  String? _passwordError;
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _problem = null;
      _emailError = switch (email) {
        '' => 'Digite o e-mail da sua conta.',
        _ when !email.contains('@') => 'Confira o e-mail: falta o @.',
        _ => null,
      };
      _passwordError = password.isEmpty ? 'Digite a sua senha.' : null;
    });
    // Focus on the first field with an error, as the student entry does.
    if (_emailError != null) {
      _emailFocus.requestFocus();
      return;
    }
    if (_passwordError != null) {
      _passwordFocus.requestFocus();
      return;
    }

    setState(() => _busy = true);
    final TeacherSignInResult result;
    try {
      result = await ref
          .read(teacherSessionProvider.notifier)
          .signIn(email, password);
    } on Exception catch (error) {
      debugPrint('Could not sign in the teacher: $error');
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
      case TeacherSignedIn():
        // Lets the platform offer to save the password, only when it worked.
        TextInput.finishAutofillContext();
        Navigator.of(context).pop();
      case WrongCredentials():
        setState(() {
          _problem = 'E-mail ou senha incorretos. Confira e tente de novo.';
          _busy = false;
        });
      case NotATeacher():
        setState(() {
          _problem =
              'Essa conta não é de professor. Use a conta que recebeu o '
              'convite.';
          _busy = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    // The device keeps one session: signing in here would unlink the student
    // from their class (interim rule, to be reviewed).
    final studentHere = session.value != null;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        body: SafeArea(
          child: Center(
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
                        'Entrar como professor',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.xs),
                    if (studentHere)
                      Text(
                        'Este aparelho está sendo usado por um aluno. Para o '
                        'aluno não perder o acesso à turma, entre como '
                        'professor no seu próprio aparelho.',
                        style: theme.textTheme.bodyLarge,
                      )
                    else
                      ..._form(theme, ready: !session.isLoading && !_busy),
                    const SizedBox(height: SpaceTokens.md),
                    AppButton(
                      label: 'Voltar para a entrada do aluno',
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

  List<Widget> _form(ThemeData theme, {required bool ready}) => [
    Text(
      'Use o e-mail e a senha da sua conta de professor. A conta é criada '
      'por convite.',
      style: theme.textTheme.bodyLarge,
    ),
    const SizedBox(height: SpaceTokens.lg),
    AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            labelText: 'E-mail',
            errorText: _emailError,
            controller: _email,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            enableSuggestions: false,
            enabled: !_busy,
          ),
          const SizedBox(height: SpaceTokens.lg),
          AppTextField(
            labelText: 'Senha',
            errorText: _passwordError,
            controller: _password,
            focusNode: _passwordFocus,
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            autocorrect: false,
            enableSuggestions: false,
            enabled: !_busy,
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    ),
    const SizedBox(height: SpaceTokens.lg),
    if (_problem case final problem?) ...[
      ProblemMessage(problem),
      const SizedBox(height: SpaceTokens.md),
    ],
    AppButton(label: 'Entrar', onPressed: ready ? _submit : null),
  ];
}
