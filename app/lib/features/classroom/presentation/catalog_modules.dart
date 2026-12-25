import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../lessons/data/data_providers.dart';

/// The modules a class may use, from the catalog kept on the device.
final catalogModulesProvider = FutureProvider.autoDispose<List<CatalogEntry>>(
  (ref) async {
    final index = await ref.watch(moduleIndexProvider.future);
    return (await index.catalog())?.modules ?? const [];
  },
  // Without a catalog the modules are simply chosen later.
  retry: (retryCount, error) => null,
);

/// What the teacher reads when there is no module to choose from.
const chooseModulesLater = 'Você pode escolher os módulos depois.';

/// One module a teacher may choose for a class.
class ModuleCheckbox extends StatelessWidget {
  const ModuleCheckbox({
    required this.title,
    required this.value,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final String title;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    title: Text(title),
    value: value,
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
    enabled: enabled,
    onChanged: (chosen) => onChanged(chosen!),
  );
}
