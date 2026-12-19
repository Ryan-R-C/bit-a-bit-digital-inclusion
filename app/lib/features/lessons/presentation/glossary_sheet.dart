import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet with one glossary term and its definition.
Future<void> showGlossaryTermSheet(BuildContext context, GlossaryEntry entry) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _GlossarySheet(
      entries: [entry],
      onClose: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

/// Opens a bottom sheet listing every term used in the lesson.
Future<void> showGlossaryListSheet(
  BuildContext context,
  List<GlossaryEntry> entries,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _GlossarySheet(
      entries: entries,
      title: 'Glossário',
      onClose: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

class _GlossarySheet extends StatelessWidget {
  const _GlossarySheet({
    required this.entries,
    required this.onClose,
    this.title,
  });

  final List<GlossaryEntry> entries;
  final String? title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SpaceTokens.md,
          0,
          SpaceTokens.md,
          SpaceTokens.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Semantics(
                header: true,
                child: Text(title!, style: text.headlineSmall),
              ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: SpaceTokens.xs,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                entry.term,
                                style: title == null
                                    ? text.headlineSmall
                                    : text.titleMedium,
                              ),
                            ),
                            const SizedBox(height: SpaceTokens.xxs),
                            Text(entry.definition, style: text.bodyLarge),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: SpaceTokens.sm),
            AppButton(label: 'Fechar', onPressed: onClose, autofocus: true),
          ],
        ),
      ),
    );
  }
}
