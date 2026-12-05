/// What the student sends for one question.
sealed class Answer {
  const Answer();
}

/// The option chosen in a single choice question (text or image).
final class ChoiceAnswer extends Answer {
  const ChoiceAnswer(this.optionId);

  final String optionId;

  @override
  bool operator ==(Object other) =>
      other is ChoiceAnswer && other.optionId == optionId;

  @override
  int get hashCode => optionId.hashCode;

  @override
  String toString() => 'ChoiceAnswer($optionId)';
}

/// The words chosen, in order, in a build answer question.
final class WordsAnswer extends Answer {
  const WordsAnswer(this.words);

  final List<String> words;

  @override
  bool operator ==(Object other) =>
      other is WordsAnswer && _sameList(other.words, words);

  @override
  int get hashCode => Object.hashAll(words);

  @override
  String toString() => 'WordsAnswer($words)';
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
