import 'package:material_ui/material_ui.dart';

/// Placeholder home page. The module list arrives in etapa 10.
class HomePage extends StatelessWidget {
  const HomePage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Em construção.', textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
