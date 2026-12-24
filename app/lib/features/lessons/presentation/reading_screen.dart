import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'simplified_reading.dart';

/// The reading tab: the simplified reading switch, how text size works and
/// where to find the narration.
class ReadingScreen extends StatelessWidget {
  const ReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leitura')),
      body: ListView(
        padding: const EdgeInsets.all(SpaceTokens.md),
        children: const [
          SimplifiedReadingSwitch(
            subtitle: 'Frases mais curtas, nas lições que têm essa versão',
          ),
          SizedBox(height: SpaceTokens.md),
          Text(
            'O tamanho do texto acompanha a configuração de fonte do celular. '
            'Para ouvir uma lição, toque em "Ouvir narração", no começo dela.',
          ),
        ],
      ),
    );
  }
}
