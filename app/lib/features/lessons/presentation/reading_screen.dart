import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The reading tab. For now it only says how text size works; the simplified
/// reading and the narration come in a later version.
class ReadingScreen extends StatelessWidget {
  const ReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leitura')),
      body: ListView(
        padding: const EdgeInsets.all(SpaceTokens.md),
        children: const [
          Text(
            'O tamanho do texto acompanha a configuração de fonte do celular. '
            'A leitura simplificada e a narração em áudio chegam numa próxima '
            'versão.',
          ),
        ],
      ),
    );
  }
}
