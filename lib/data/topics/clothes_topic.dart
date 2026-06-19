import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final clothesTopic = Topic(
  id: 'clothes',
  title: 'Clothes',
  titleUz: 'Kiyimlar',
  emoji: '👕',
  color: const Color(0xFFEC407A),
  reading: const ReadingContent(
    text: 'I wear a shirt and trousers. My sister wears a dress.',
    questions: [
      Question(
        prompt: 'What does the boy wear?',
        options: [
          'dress and hat',
          'shirt and trousers',
          'jacket and shorts',
          't-shirt and jeans',
        ],
        correctIndex: 1,
      ),
      Question(
        prompt: 'What does his sister wear?',
        options: ['dress', 'shirt', 'jacket', 'skirt'],
        correctIndex: 0,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'I wear a jacket. It is cold outside.',
    questions: [
      Question(
        prompt: 'What does he wear?',
        options: ['t-shirt', 'jacket', 'dress', 'hat'],
        correctIndex: 1,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write what you wear.',
    uzbekPrompt: 'Nima kiyganingiz haqida yozing.',
    minSentences: 3,
    suggestedKeywords: ['wear', 'shirt', 'trousers', 'shoes', 'jacket'],
    sampleAnswer: 'I wear a blue shirt and black trousers. I wear white shoes. I like my clothes.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Describe your clothes.',
    uzbekPrompt: 'Kiyimlaringizni tasvirlab bering.',
    modelAnswer: 'I am wearing a red t-shirt and blue jeans. I have white sneakers.',
  ),
  vocabulary: const [
    VocabItem(english: 'Shirt', uzbek: 'ko\'ylak', emoji: '👔'),
    VocabItem(english: 'T-shirt', uzbek: 'futbolka', emoji: '👕'),
    VocabItem(english: 'Trousers', uzbek: 'shim', emoji: '👖'),
    VocabItem(english: 'Dress', uzbek: 'ko\'ylak (ayollar)', emoji: '👗'),
    VocabItem(english: 'Jacket', uzbek: 'kurtka', emoji: '🧥'),
    VocabItem(english: 'Shoes', uzbek: 'oyoq kiyim', emoji: '👟'),
    VocabItem(english: 'Hat', uzbek: 'shlyapa', emoji: '👒'),
    VocabItem(english: 'Cap', uzbek: 'kepka', emoji: '🧢'),
    VocabItem(english: 'Socks', uzbek: 'paypoq', emoji: '🧦'),
    VocabItem(english: 'Skirt', uzbek: 'yubka', emoji: '🩱'),
    VocabItem(english: 'Jeans', uzbek: 'jinsi', emoji: '👖'),
    VocabItem(english: 'Shorts', uzbek: 'shortik', emoji: '🩳'),
    VocabItem(english: 'Sandals', uzbek: 'sandal', emoji: '🩴'),
    VocabItem(english: 'Coat', uzbek: 'palto', emoji: '🧥'),
  ],
);
