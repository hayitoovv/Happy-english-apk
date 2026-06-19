import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final foodTopic = Topic(
  id: 'food',
  title: 'Food and Drinks',
  titleUz: 'Ovqat va ichimliklar',
  emoji: '🍎',
  color: const Color(0xFFEF5350),
  reading: const ReadingContent(
    text: 'I like apples and bananas. I drink milk and juice. I don\'t like coffee.',
    questions: [
      Question(
        prompt: 'What does he like?',
        options: [
          'apples and bananas',
          'coffee and tea',
          'meat and fish',
          'bread and cheese',
        ],
        correctIndex: 0,
      ),
      Question(
        prompt: 'What does he not like?',
        options: ['milk', 'juice', 'coffee', 'water'],
        correctIndex: 2,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'I eat bread and drink tea. I like sweet food.',
    questions: [
      Question(
        prompt: 'What does he drink?',
        options: ['milk', 'tea', 'juice', 'water'],
        correctIndex: 1,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write about your favorite food.',
    uzbekPrompt: 'Yoqtirgan ovqatingiz haqida yozing.',
    minSentences: 4,
    suggestedKeywords: ['favorite', 'food', 'eat', 'drink', 'like'],
    sampleAnswer:
        'My favorite food is pilaf. I eat it with my family. '
        'I also like apples and bread. I drink tea every day.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Talk about your favorite food.',
    uzbekPrompt: 'Yoqtirgan taomingiz haqida gapiring.',
    modelAnswer: 'I like apples. They are sweet. I drink milk every morning.',
  ),
  vocabulary: const [
    VocabItem(english: 'Apple', uzbek: 'olma', emoji: '🍎'),
    VocabItem(english: 'Banana', uzbek: 'banan', emoji: '🍌'),
    VocabItem(english: 'Bread', uzbek: 'non', emoji: '🍞'),
    VocabItem(english: 'Milk', uzbek: 'sut', emoji: '🥛'),
    VocabItem(english: 'Juice', uzbek: 'sharbat', emoji: '🧃'),
    VocabItem(english: 'Water', uzbek: 'suv', emoji: '💧'),
    VocabItem(english: 'Coffee', uzbek: 'qahva', emoji: '☕'),
    VocabItem(english: 'Tea', uzbek: 'choy', emoji: '🍵'),
    VocabItem(english: 'Cheese', uzbek: 'pishloq', emoji: '🧀'),
    VocabItem(english: 'Meat', uzbek: 'go\'sht', emoji: '🥩'),
    VocabItem(english: 'Sweet', uzbek: 'shirinlik', emoji: '🍬'),
    VocabItem(english: 'Salt', uzbek: 'tuz', emoji: '🧂'),
    VocabItem(english: 'Sugar', uzbek: 'shakar', emoji: '🍚'),
    VocabItem(english: 'Salad', uzbek: 'salat', emoji: '🥗'),
  ],
);
