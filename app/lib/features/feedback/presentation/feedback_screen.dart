import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Screen that shows quiz results after submission.
///
/// Displays:
/// - Percentage score (rounded, 0-100)
/// - Correct/incorrect count
/// - Explanations for each question
/// - Options to retry or continue
class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({
    required this.correctCount,
    required this.totalCount,
    required this.results,
    required this.onRetry,
    required this.onContinue,
    super.key,
  });

  final int correctCount;
  final int totalCount;
  final List<FeedbackResult> results;
  final VoidCallback onRetry;
  final VoidCallback onContinue;

  double get percentage => totalCount == 0 ? 0 : correctCount / totalCount;

  @override
  Widget build(BuildContext context) {
    final percentageStr = '${(percentage * 100).round()}%';

    return Semantics(
      label: 'Tela de resultado do quiz',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Resultado'),
          leading: null, // No back button, user must choose next action
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Score display
                SizedBox(
                  height: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularPercentIndicator(
                        radius: 60,
                        lineWidth: 8,
                        progress: percentage,
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceContainer,
                        color: percentage >= 0.75
                            ? Theme.of(context).colorScheme.primary
                            : percentage >= 0.5
                                ? Theme.of(context).colorScheme.secondary
                                : Theme.of(context).colorScheme.error,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Semantics(
                            label:
                                'Sua pontuação é de ${percentageStr}',
                            child: Text(
                              percentageStr,
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                          ),
                          Semantics(
                            label:
                                'Você acertou $correctCount de $totalCount perguntas',
                            child: Text(
                              '${correctCount}/${totalCount} acertos',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Correct answers count
                Semantics(
                  textSelect: true,
                  child: Text(
                    correctCount == totalCount
                        ? 'Parabéns! Todas as respostas corretas!'
                        : correctCount >= totalCount / 2
                            ? 'Muito bem! Continue aprendendo!'
                            : 'Continue practicando!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 24),

                // Detailed results
                Expanded(
                  child: Semantics(
                    label:
                        'Detalhes das ${results.length} respostas',
                    child: ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final result = results[index];
                        return Semantics(
                          label: result.isCorrect
                              ? 'Resposta ${index + 1}: Correta'
                              : 'Resposta ${index + 1}: Incorreta',
                          child: AppFeedbackPanel(
                            kind: result.isCorrect
                                ? AppFeedbackPanelKind.correct
                                : AppFeedbackPanelKind.notYet,
                            title: 'Pergunta ${index + 1}',
                            message: 'Sua resposta: ${result.selectedAnswer}.\n${result.isCorrect ? 'Correta!' : 'A correta é: ${result.correctAnswer}'}',
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: Semantics(
            button: true,
            label: 'Refazer quiz',
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Refazer',
                    variant: AppButtonVariant.outlined,
                    onPressed: onRetry,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Continuar para a próxima lição',
                    child: AppButton(
                      label: 'Continuar',
                      onPressed: onContinue,
                      icon: Icons.arrow_forward,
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
}

/// Result for a single question in the feedback.
class FeedbackResult {
  FeedbackResult({
    required this.prompt,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final String prompt;
  final String selectedAnswer;
  final String correctAnswer;
  final bool isCorrect;
}

/// Result for a single question in the feedback.
class CircularPercentIndicator extends StatelessWidget {
  const CircularPercentIndicator({
    required this.radius,
    required this.lineWidth,
    required this.progress,
    required this.backgroundColor,
    required this.color,
    super.key,
  });

  final double radius;
  final double lineWidth;
  final double progress;
  final Color backgroundColor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: CustomPaint(
        painter: _CircularPercentPainter(
          progress: progress,
          backgroundColor: backgroundColor,
          color: color,
          lineWidth: lineWidth,
        ),
      ),
    );
  }
}

class _CircularPercentPainter extends CustomPainter {
  _CircularPercentPainter({
    required this.progress,
    required this.backgroundColor,
    required this.color,
    required this.lineWidth,
  });

  final double progress;
  final Color backgroundColor;
  final Color color;
  final double lineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - lineWidth) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularPercentPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.lineWidth != lineWidth;
}