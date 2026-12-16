import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Screen for students to enter their class code and nickname.
///
/// - Class code: 6 alphanumeric characters (A-Z, 2-9), format `ABC-234`
/// - Nickname: 2-20 characters, letters/digits/spaces, NFC normalized
///
/// Errors are shown inline under each field.
class EnterClassScreen extends StatefulWidget {
  const EnterClassScreen({required this.onJoin, required this.onBack, super.key});

  final void Function(String classCode, String nickname) onJoin;
  final VoidCallback onBack;

  @override
  State<EnterClassScreen> createState() => _EnterClassScreenState();
}

class _EnterClassScreenState extends State<EnterClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _classCodeController = TextEditingController();
  final _nicknameController = TextEditingController();

  String? _classCodeError;
  String? _nicknameError;

  @override
  void dispose() {
    _classCodeController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  void _validateClassCode(String value) {
    final normalized = value.replaceAll(RegExp('[ -]'), '').toUpperCase();
    if (normalized.length != 6) {
      setState(() => _classCodeError = 'Código inválido. Use 6 caracteres (ex.: ABC-234).');
      return;
    }
    const alphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
    for (final char in normalized.split('')) {
      if (!alphabet.contains(char)) {
        setState(() => _classCodeError = 'Use apenas letras e números.');
        return;
      }
    }
    setState(() => _classCodeError = null);
  }

  void _validateNickname(String value) {
    final length = value.runes.length;
    if (length < 2) {
      setState(() => _nicknameError = 'Mínimo de 2 caracteres.');
      return;
    }
    if (length > 20) {
      setState(() => _nicknameError = 'Máximo de 20 caracteres.');
      return;
    }
    if (value != value.trim()) {
      setState(() => _nicknameError = 'Não pode começar ou terminar com espaço.');
      return;
    }
    if (!RegExp(r'^[A-Za-z0-9À-ÖØ-öø-ÿ ]+$').hasMatch(value)) {
      setState(() => _nicknameError = 'Use letras, números e espaços.');
      return;
    }
    setState(() => _nicknameError = null);
  }

  void _submit() {
    _validateClassCode(_classCodeController.text);
    _validateNickname(_nicknameController.text);

    if (_classCodeError != null || _nicknameError != null) return;

    final classCode = _classCodeController.text.replaceAll(RegExp('[ -]'), '').toUpperCase();
    final nickname = _nicknameController.text.trim();

    widget.onJoin(classCode, nickname);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tela de entrada de turma',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Entrar na turma'),
          leading: Semantics(
            button: true,
            label: 'Voltar',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: widget.onBack,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    textSelect: true,
                    child: Text(
                      'Qual é o código da sua turma?',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    textSelect: true,
                    child: Text(
                      'Encontre o código impresso no material do professor ou na placa da sala.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Class code field
                  TextFormField(
                    controller: _classCodeController,
                    decoration: InputDecoration(
                      labelText: 'Código da turma',
                      hintText: 'ABC-234',
                      errorText: _classCodeError,
                      keyboardType: TextInputType.datetime,
                    ),
                    onChanged: _validateClassCode,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 6,
                    // Accessibility: associate error with field
                    errorMaxLines: 2,
                  ),
                  const SizedBox(height: 24),

                  // Nickname field
                  TextFormField(
                    controller: _nicknameController,
                    decoration: InputDecoration(
                      labelText: 'Seu apelido',
                      hintText: 'Ex.: Maria',
                      errorText: _nicknameError,
                    ),
                    onChanged: _validateNickname,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 20,
                    errorMaxLines: 2,
                  ),
                  const SizedBox(height: 48),

                  // Join button
                  Semantics(
                    button: true,
                    label: 'Entrar - Botão para entrar na turma',
                    child: FilledButton(
                      onPressed: _classCodeController.text.isNotEmpty &&
                              _nicknameController.text.isNotEmpty &&
                              _classCodeError == null &&
                              _nicknameError == null
                          ? _submit
                          : null,
                      child: const Text('Entrar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}