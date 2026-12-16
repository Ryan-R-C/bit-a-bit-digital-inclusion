import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A screen that displays a quiz with multiple-choice questions.
class QuizScreen extends StatelessWidget {
  const QuizScreen({
    required this.onComplete,
    required this.onBack,
    super.key,
  });

  final VoidCallback onBack;
  final void Function() onComplete;

  // Sample questions for development
  static const _questions = [
    {
      'id': 'q1',
      'type': 'singleChoiceText',
      'prompt': 'Qual é a capital da França?',
      'options': [
        {'text': 'Paris', 'isCorrect': true},
        {'text': 'Londres', 'isCorrect': false},
        {'text': 'Madri', 'isCorrect': false},
        {'text': 'Roma', 'isCorrect': false},
      ],
    },
    {
      'id': 'q2',
      'type': 'singleChoiceText',
      'prompt': 'Qual evento marca o início da Era do Computador?',
      'options': [
        {'text': 'Invenção do computador analógico', 'isCorrect': true},
        {'text': 'Primeiro programador', 'isCorrect': false},
        {'text': 'Primeiro processador', 'isCorrect': false},
        {'text': 'Internet surgindo', 'isCorrect': false},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tela de quiz',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz'),
          leading: Semantics(
            button: true,
            label: 'Voltar',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
          ),
        ),
        body: Semantics(
          label: 'Conteúdo do quiz com ${questions.length} perguntas',
          child: QuizContent(questions: _questions),
        ),
        bottomBarBuilder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Semantics(
              button: true,
              label: state.allowed ? 'Confirmar respostas' : 'Selecione uma opção para cada pergunta',
              child: AppButton(
                label: 'Confirmar respostas',
                onPressed: () {
                  // Validate answers
                  if (state.allowed) {
                    onComplete();
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Displays quiz questions.
class QuizContent extends StatefulWidget {
  const QuizContent({required this.questions, super.key});

  final List<Map<String, dynamic>> questions;

  @override
  State<QuizContent> createState() => _QuizContentState();
}

class _QuizContentState extends State<QuizContent> {
  final Map<String, int> _answers = {}; // questionId -> selectedOptionIndex

  void _selectOption(String questionId, int optionIndex) {
    setState(() {
      _answers[questionId] = optionIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.questions;

    if (questions.isEmpty) {
      return const Center(child: Text('Nenhuma pergunta disponível.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            label: 'Instruções: Responda às perguntas a seguir',
            child: Text(
              'Responda as perguntas',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 16),

          for (var i = 0; i < questions.length; i++) ...[
            Semantics(
              header: true,
              label: 'Pergunta ${i + 1} de ${questions.length}',
              child: Text(
                'Pergunta ${i + 1}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            AppQuestion(
              question: questions[i],
              selectedAnswer: _answers[questions[i]['id'] as String],
              onSelect: (index) => _selectOption(questions[i]['id'] as String, index),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

/// Renders a single quiz question.
class AppQuestion extends StatelessWidget {
  const AppQuestion({
    required this.question,
    required this.selectedAnswer,
    required this.onSelect,
    super.key,
  });

  final Map<String, dynamic> question;
  final int? selectedAnswer;
  final void Function(int) onSelect;

  @override
  Widget build(BuildContext context) {
    final type = question['type'] as String;

    if (type.startsWith('singleChoice')) {
      return AppSingleChoiceQuestion(
        prompt: question['prompt'] as String,
        options: List<Map<String, dynamic>>.from(question['options'] as List),
        selectedAnswer: selectedAnswer,
        onSelect: onSelect,
      );
    }

    if (type == 'buildAnswer') {
      return AppBuildAnswerQuestion(
        prompt: question['prompt'] as String,
        words: List<String>.from(question['words'] as List),
        answer: question['answer'] as List<String>,
        selectedAnswer: selectedAnswer,
        onSelect: (index) {
          // Build answer logic
        },
      );
    }

    return Container(); // Unknown type
  }
}

/// Render a single-choice question with text options.
class AppSingleChoiceQuestion extends StatelessWidget {
  const AppSingleChoiceQuestion({
    required this.prompt,
    required this.options,
    required this.selectedAnswer,
    required this.onSelect,
    super.key,
  });

  final String prompt;
  final List<Map<String, dynamic>> options;
  final int? selectedAnswer;
  final void Function(int) onSelect;

  AnswerOptionState _optionState(int i, bool isCorrect) {
    if (selectedAnswer == null) return AnswerOptionState.normal;
    if (i == selectedAnswer) {
      return isCorrect ? AnswerOptionState.correct : AnswerOptionState.selected;
    }
    return AnswerOptionState.normal;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pergunta: $prompt',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            textSelect: true,
            child: Text(prompt, style: Theme.of(context).textTheme.bodyLarge),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < options.length; i++) ...[
            Semantics(
              button: true,
              label: options[i]['text'] as String,
              child: AppAnswerOption(
                label: options[i]['text'] as String,
                state: _optionState(i, options[i]['isCorrect'] as bool? ?? false),
                onPressed: () => onSelect(i),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Render a build-answer question (drag words into correct order).
class AppBuildAnswerQuestion extends StatelessWidget {
  const AppBuildAnswerQuestion({
    required this.prompt,
    required this.words,
    required this.answer,
    required this.selectedAnswer,
    required this.onSelect,
    super.key,
  });

  final String prompt;
  final List<String> words;
  final List<String> answer;
  final int? selectedAnswer;
  final void Function(int) onSelect;

  @override
  Widget build(BuildContext context) {
    // For now, a simple list of words
    return Semantics(
      label: 'Pergunta: $prompt',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            textSelect: true,
            child: Text(prompt, style: Theme.of(context).textTheme.bodyLarge),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < words.length; i++)
                Semantics(
                  button: true,
                  label: words[i],
                  child: FilterChip(
                    label: Text(words[i]),
                    selected: selectedAnswer == i,
                    onSelected: (selected) => onSelect(i),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}