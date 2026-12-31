import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../lessons/presentation/progress_sync_providers.dart';
import 'session.dart';

/// "Sair": the student leaves this device, for a computer shared with the
/// next class (RN-03). It asks first, sends what is waiting, and warns
/// before deleting what could not be sent. Coming back with the same
/// nickname needs the teacher to allow a change of device (RN-51).
class StudentSignOutButton extends ConsumerWidget {
  const StudentSignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> signOut() async {
      final session = ref.read(sessionProvider.notifier);
      final sent = await showDialog<_Sent>(
        context: context,
        barrierLabel: 'Fechar',
        builder: (context) => const _ConfirmDialog(),
      );
      // Null also when the student was taken off the device meanwhile and
      // the dialog closed with the other screens.
      if (sent == null || !context.mounted) return;
      if (sent == _Sent.notAll) {
        final anyway = await showDialog<bool>(
          context: context,
          barrierLabel: 'Fechar',
          builder: (context) => const _UnsentDialog(),
        );
        if (!(anyway ?? false) || !context.mounted) return;
      }
      await session.signOut();
    }

    return AppButton(
      label: 'Sair',
      variant: AppButtonVariant.text,
      onPressed: signOut,
    );
  }
}

/// Whether the server got everything before the student leaves.
enum _Sent { all, notAll }

/// Asks, then sends what is waiting while it says so.
class _ConfirmDialog extends ConsumerStatefulWidget {
  const _ConfirmDialog();

  @override
  ConsumerState<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends ConsumerState<_ConfirmDialog> {
  static const _title = 'Sair da turma?';
  bool _sending = false;

  Future<void> _confirm() async {
    setState(() => _sending = true);
    final all = await ref.read(sendBeforeSignOutProvider)();
    if (!mounted) return;
    // If the send found the student gone, the dialog was already closed with
    // the other screens: popping again would close the screen under it.
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(all ? _Sent.all : _Sent.notAll);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_sending,
      child: AlertDialog(
        scrollable: true,
        // Narrow margins leave room for large text on small phones.
        insetPadding: const EdgeInsets.all(SpaceTokens.md),
        semanticLabel: _title,
        title: const Text(_title),
        content: _sending
            ? Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    const SizedBox.square(
                      dimension: SizeTokens.icon,
                      child: CircularProgressIndicator(),
                    ),
                    const SizedBox(width: SpaceTokens.md),
                    Expanded(
                      child: Text(
                        'Enviando seu progresso…',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              )
            : Text(
                'Seu progresso continua guardado na turma. Para entrar de '
                'novo, neste ou em outro aparelho, peça ao professor para '
                'liberar a troca de aparelho.',
                style: theme.textTheme.bodyLarge,
              ),
        actions: [
          if (!_sending) ...[
            AppButton(
              label: 'Cancelar',
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(label: 'Sair', onPressed: _confirm),
          ],
        ],
      ),
    );
  }
}

/// What was not sent is lost on leaving: the student decides.
class _UnsentDialog extends StatelessWidget {
  const _UnsentDialog();

  static const _title = 'Progresso não enviado';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(SpaceTokens.md),
      semanticLabel: _title,
      title: const Text(_title),
      content: Text(
        'Parte do seu progresso ainda não chegou ao servidor, porque não há '
        'conexão agora. Se sair, essa parte será perdida.',
        style: theme.textTheme.bodyLarge,
      ),
      actions: [
        AppButton(
          label: 'Cancelar',
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Sair mesmo assim',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
