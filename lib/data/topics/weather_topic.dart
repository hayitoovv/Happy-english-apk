import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final weatherTopic = Topic(
  id: 'weather',
  title: 'Weather',
  titleUz: 'Ob-havo',
  emoji: '☀️',
  color: const Color(0xFF29B6F6),
  reading: const ReadingContent(
    text: 'Today is sunny. It is warm. I like sunny days.',
    questions: [
      Question(
        prompt: 'What is the weather today?',
        options: ['rainy', 'sunny', 'snowy', 'cloudy'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'Is it warm or cold?',
        options: ['warm', 'cold'],
        correctIndex: 0,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'It is rainy today. I need an umbrella.',
    questions: [
      Question(
        prompt: 'What is the weather?',
        options: ['sunny', 'cloudy', 'rainy', 'snowy'],
        correctIndex: 2,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write about today\'s weather.',
    uzbekPrompt: 'Bugungi ob-havo haqida yozing.',
    minSentences: 3,
    suggestedKeywords: ['today', 'weather', 'sunny', 'cold', 'warm'],
    sampleAnswer:
        'Today is cloudy. It is a bit cold. I wear a warm jacket.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Describe the weather.',
    uzbekPrompt: 'Ob-havoni tasvirlab bering.',
    modelAnswer: 'Today is sunny and warm. I like this weather.',
  ),
  vocabulary: const [
    VocabItem(english: 'Sunny', uzbek: 'quyoshli', emoji: '☀️'),
    VocabItem(english: 'Rainy', uzbek: 'yomg\'irli', emoji: '🌧️'),
    VocabItem(english: 'Cloudy', uzbek: 'bulutli', emoji: '☁️'),
    VocabItem(english: 'Snowy', uzbek: 'qorli', emoji: '❄️'),
    VocabItem(english: 'Windy', uzbek: 'shamolli', emoji: '💨'),
    VocabItem(english: 'Hot', uzbek: 'issiq', emoji: '🔥'),
    VocabItem(english: 'Cold', uzbek: 'sovuq', emoji: '🥶'),
    VocabItem(english: 'Warm', uzbek: 'iliq', emoji: '🌤️'),
    VocabItem(english: 'Rain', uzbek: 'yomg\'ir', emoji: '🌦️'),
    VocabItem(english: 'Umbrella', uzbek: 'soyabon', emoji: '☂️'),
    VocabItem(english: 'Sun', uzbek: 'quyosh', emoji: '🌞'),
    VocabItem(english: 'Weather', uzbek: 'ob-havo', emoji: '🌈'),
    VocabItem(english: 'Climate', uzbek: 'iqlim', emoji: '🌍'),
    VocabItem(english: 'Foggy', uzbek: 'tumanli', emoji: '🌫️'),
  ],
);
