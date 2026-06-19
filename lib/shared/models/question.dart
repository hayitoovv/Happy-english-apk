enum QuestionType { multipleChoice, trueFalse, fillBlank }

class Question {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final QuestionType type;

  const Question({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.type = QuestionType.multipleChoice,
  });

  String get correctAnswer => options[correctIndex];
}
