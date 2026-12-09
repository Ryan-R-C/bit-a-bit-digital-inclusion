import 'package:material_ui/material_ui.dart';

/// Download size in megabytes, rounded up to one decimal, as Brazilian
/// Portuguese writes it ("2,4 MB").
String formatMegabytes(int bytes) {
  const megabyte = 1024 * 1024;
  final tenths = (bytes * 10 / megabyte).ceil().clamp(1, 1 << 31);
  return '${tenths ~/ 10},${tenths % 10} MB';
}

/// Tells the student that a module can be downloaded or updated. It never
/// downloads by itself: the student chooses when (decision of 09/12/2026).
/// The old version keeps working until the new one is downloaded.
class ModuleUpdateNotice extends StatelessWidget {
  const ModuleUpdateNotice({
    required this.moduleTitle,
    required this.downloadBytes,
    required this.isUpdate,
    required this.onDownload,
    super.key,
  });

  final String moduleTitle;
  final int downloadBytes;
  final bool isUpdate;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final size = formatMegabytes(downloadBytes);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUpdate
                  ? 'Há uma versão nova de "$moduleTitle" ($size).'
                  : '"$moduleTitle" está disponível para baixar ($size).',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Se puder, baixe no Wi-Fi da escola.'),
            if (isUpdate) ...[
              const SizedBox(height: 4),
              const Text(
                'Você continua usando a versão atual até o download terminar.',
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onDownload,
              child: Text('Baixar agora ($size)'),
            ),
          ],
        ),
      ),
    );
  }
}
