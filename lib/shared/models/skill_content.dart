import 'question.dart';

class ReadingContent {
  final String text;
  final List<Question> questions;

  const ReadingContent({required this.text, required this.questions});
}

class ListeningContent {
  final String script;
  final List<Question> questions;

  const ListeningContent({required this.script, required this.questions});
}

class WritingTask {
  final String prompt;
  final String uzbekPrompt;
  final int minSentences;
  final List<String> suggestedKeywords;
  final String sampleAnswer;

  const WritingTask({
    required this.prompt,
    required this.uzbekPrompt,
    required this.minSentences,
    required this.suggestedKeywords,
    required this.sampleAnswer,
  });
}

class SpeakingTask {
  final String prompt;
  final String uzbekPrompt;
  final String modelAnswer;

  const SpeakingTask({
    required this.prompt,
    required this.uzbekPrompt,
    required this.modelAnswer,
  });
}
