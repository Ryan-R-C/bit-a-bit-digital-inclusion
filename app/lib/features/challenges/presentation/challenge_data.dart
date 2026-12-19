import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../lessons/data/data_providers.dart';

/// Everything the challenge screen needs: the rules of the lesson, its text
/// and the game rules.
final class ChallengeData {
  const ChallengeData({
    required this.lesson,
    required this.lessonContent,
    required this.moduleContent,
    required this.rules,
  });

  final Lesson lesson;
  final LessonContent lessonContent;
  final ModuleContent moduleContent;

  /// Null when no rules were downloaded yet.
  final GameRules? rules;
}

/// Key: (module id, lesson id).
final challengeDataProvider = FutureProvider.autoDispose
    .family<ChallengeData, (String, String)>((ref, key) async {
      final (moduleId, lessonId) = key;
      final module = await (await ref.watch(moduleRepositoryProvider.future))
          .module(moduleId);
      final content = await (await ref.watch(
        moduleContentRepositoryProvider.future,
      )).content(moduleId);
      if (module == null || content == null) {
        throw StateError('Module $moduleId is not downloaded.');
      }
      final index = module.indexOfLesson(lessonId);
      final lessonContent = content.lesson(lessonId);
      if (index < 0 || lessonContent == null) {
        throw StateError('Lesson $moduleId/$lessonId not found.');
      }
      return ChallengeData(
        lesson: module.lessons[index],
        lessonContent: lessonContent,
        moduleContent: content,
        rules: await ref.watch(gameRulesProvider.future),
      );
    });

/// Key: (module id, image id).
final challengeImageProvider = FutureProvider.autoDispose
    .family<Uint8List?, (String, String)>((ref, key) async {
      final repository = await ref.watch(
        moduleContentRepositoryProvider.future,
      );
      return repository.imageBytes(key.$1, key.$2);
    });
