import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../challenges/presentation/challenge_screen.dart';
import '../data/data_providers.dart';
import 'glossary_sheet.dart';
import 'narration_bar.dart';
import 'simplified_reading.dart';

/// Reading screen of one lesson: narration, text, images and glossary. When
/// the lesson has a simplified text, a switch chooses which one is shown
/// (RN-05).
class LessonScreen extends ConsumerWidget {
  const LessonScreen({
    required this.moduleId,
    required this.lessonId,
    super.key,
  });

  final String moduleId;
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(moduleContentRepositoryProvider);
    return repository.when(
      loading: () => const _LoadingView(),
      error: (_, _) => const _NotFoundView(),
      data: (repo) => FutureBuilder<ModuleContent?>(
        future: repo.content(moduleId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _LoadingView();
          }
          final content = snapshot.data;
          final lesson = content?.lesson(lessonId);
          if (content == null || lesson == null) return const _NotFoundView();
          return _LessonView(
            moduleId: moduleId,
            content: content,
            lesson: lesson,
            repository: repo,
          );
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Semantics(
        label: 'Carregando a lição',
        child: const CircularProgressIndicator(),
      ),
    ),
  );
}

class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(SpaceTokens.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Não encontramos esta lição.',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SpaceTokens.md),
            AppButton(
              label: 'Voltar',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LessonView extends ConsumerWidget {
  const _LessonView({
    required this.moduleId,
    required this.content,
    required this.lesson,
    required this.repository,
  });

  final String moduleId;
  final ModuleContent content;
  final LessonContent lesson;
  final ModuleContentRepository repository;

  /// The glossary entries of [blocks], each once, in reading order.
  List<GlossaryEntry> _terms(List<ContentBlock> blocks) {
    final seen = <String>{};
    final terms = <GlossaryEntry>[];
    for (final block in blocks) {
      if (block is! ParagraphBlock) continue;
      for (final id in block.glossaryIds) {
        final entry = content.glossary[id];
        if (entry != null && seen.add(id)) terms.add(entry);
      }
    }
    return terms;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final hasSimplified = lesson.simplifiedBody.isNotEmpty;
    final simplified = ref.watch(simplifiedReadingProvider) && hasSimplified;
    final blocks = simplified ? lesson.simplifiedBody : lesson.body;
    final terms = _terms(blocks);
    return Scaffold(
      appBar: AppBar(
        title: Text(content.title, style: text.titleMedium),
        actions: [
          if (terms.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: SpaceTokens.xs),
              child: AppButton(
                label: 'Glossário',
                variant: AppButtonVariant.text,
                icon: Icons.menu_book_outlined,
                onPressed: () => showGlossaryListSheet(context, terms),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(SpaceTokens.md),
              children: [
                Semantics(
                  header: true,
                  child: Text(lesson.title, style: text.headlineMedium),
                ),
                const SizedBox(height: SpaceTokens.md),
                if (lesson.audio case final audio?) ...[
                  NarrationBar(
                    moduleId: moduleId,
                    lessonId: lesson.id,
                    audio: audio,
                  ),
                  const SizedBox(height: SpaceTokens.md),
                ],
                if (hasSimplified) ...[
                  const SimplifiedReadingSwitch(subtitle: 'Frases mais curtas'),
                  const SizedBox(height: SpaceTokens.md),
                ],
                for (final block in blocks) ...[
                  _buildBlock(context, block),
                  const SizedBox(height: SpaceTokens.md),
                ],
                const SizedBox(height: SpaceTokens.sm),
                AppButton(
                  label: 'Começar os desafios',
                  icon: Icons.arrow_forward,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChallengeScreen(
                        moduleId: moduleId,
                        lessonId: lesson.id,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBlock(BuildContext context, ContentBlock block) {
    switch (block) {
      case ParagraphBlock():
        return _Paragraph(block: block, glossary: content.glossary);
      case ImageBlock():
        final image = content.images[block.imageId];
        if (image == null) return const SizedBox.shrink();
        return _LessonImage(
          image: image,
          bytes: repository.imageBytes(moduleId, image.id),
        );
    }
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.block, required this.glossary});

  final ParagraphBlock block;
  final Map<String, GlossaryEntry> glossary;

  @override
  Widget build(BuildContext context) {
    final entries = [for (final id in block.glossaryIds) ?glossary[id]];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          block.text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
        ),
        if (entries.isNotEmpty)
          Wrap(
            spacing: SpaceTokens.xs,
            children: [
              for (final entry in entries)
                AppButton(
                  label: entry.term,
                  variant: AppButtonVariant.text,
                  icon: Icons.help_outline,
                  onPressed: () => showGlossaryTermSheet(context, entry),
                ),
            ],
          ),
      ],
    );
  }
}

class _LessonImage extends StatelessWidget {
  const _LessonImage({required this.image, required this.bytes});

  final ContentImage image;
  final Future<Uint8List?> bytes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<Uint8List?>(
          future: bytes,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data != null) {
              return Image.memory(
                data,
                semanticLabel: image.alt,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _MissingImage(alt: image.alt),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: SizeTokens.touchTarget,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _MissingImage(alt: image.alt);
          },
        ),
        const SizedBox(height: SpaceTokens.xxs),
        Text('${image.credit} — ${image.license}', style: text.bodySmall),
      ],
    );
  }
}

class _MissingImage extends StatelessWidget {
  const _MissingImage({required this.alt});

  final String alt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SpaceTokens.md),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(RadiusTokens.lg),
      ),
      child: Text(
        'Imagem indisponível. Descrição: $alt',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
