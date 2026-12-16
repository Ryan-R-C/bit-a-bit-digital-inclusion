import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A screen that displays a single lesson with its content.
///
/// Shows title, body (paragraphs and images), glossary terms,
/// and audio narration (when available).
class LessonScreen extends StatelessWidget {
  const LessonScreen({
    required this.lessonId,
    required this.onQuiz,
    required this.onBack,
    super.key,
  });

  final String lessonId;
  final VoidCallback onBack;
  final VoidCallback onQuiz;

  // Sample lesson data for development
  static const _lesson = {
    'id': 'history-01',
    'title': 'As primeiras máquinas',
    'module': 'historia-da-computacao',
    'status': 'ready', // ready/done/blocked
    'progress': 1.0,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_lesson['title'] as String),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        actions: [
          // Audio narration button (when available)
          IconButton(
            icon: const Icon(Icons.audiotrack),
            onPressed: () {
              // TODO: Play narration audio
            },
          ),
          // Glossary toggle
          IconButton(
            icon: const Icon(Icons.book),
            onPressed: () {
              // TODO: Show glossary panel
            },
          ),
        ],
      ),
      body: LessonContentViewer(
        lessonId: lessonId,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: AppButton(
          label: 'Iniciar quiz',
          variant: AppButtonVariant.filled,
          icon: Icons.quiz,
          onPressed: (_lesson['status'] as String) == 'done' ? null : onQuiz,
        ),
      ),
    );
  }
}

/// Displays the lesson content (body) with paragraphs and images.
class LessonContentViewer extends StatelessWidget {
  const LessonContentViewer({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    // Sample content blocks for development
    final blocks = [
      {
        'type': 'paragraph',
        'text':
            'Os primeiros dispositivos que podemos chamar de "computadores" surgiram no século XIX, durante a Revolução Industrial.',
      },
      {
        'type': 'image',
        'alt': 'Imagem ilustrativa de uma máquina de cálculo antiga',
      },
      {
        'type': 'paragraph',
        'text':
            'A máquina de Charles Babbage, a "Diferença" e a "Analítica", são consideradas os protótipos dos computadores modernos.',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress indicator (when lesson is in progress)
          const SizedBox(height: 8),
          if (false) // Show progress when applicable
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: 0.5,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('50% concluído', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),

          // Render content blocks
          for (final block in blocks) ...[
            if (block['type'] == 'paragraph')
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  block['text'] as String,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            if (block['type'] == 'image')
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Center(
                  child: SizedBox(
                    height: 150,
                    width: 200,
                    child: Icon(
                      Icons.image,
                      size: 80,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}