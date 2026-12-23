import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether lessons show their simplified text (RN-05). One choice for the
/// whole app, shared by the lesson screen and the Leitura tab. Kept in
/// memory only for now: it goes back to off when the app restarts.
final simplifiedReadingProvider =
    NotifierProvider<SimplifiedReadingNotifier, bool>(
      SimplifiedReadingNotifier.new,
    );

/// Holds the simplified reading choice; it starts off.
class SimplifiedReadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// Turns the simplified reading on or off.
  void choose(bool on) => state = on;
}

/// The "Leitura simplificada" switch, bound to [simplifiedReadingProvider].
/// The [subtitle] says what the switch changes on each screen.
class SimplifiedReadingSwitch extends ConsumerWidget {
  const SimplifiedReadingSwitch({required this.subtitle, super.key});

  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    title: const Text('Leitura simplificada'),
    subtitle: Text(subtitle),
    contentPadding: EdgeInsets.zero,
    value: ref.watch(simplifiedReadingProvider),
    onChanged: ref.read(simplifiedReadingProvider.notifier).choose,
  );
}
