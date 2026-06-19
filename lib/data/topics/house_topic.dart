import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final houseTopic = Topic(
  id: 'house',
  title: 'My House',
  titleUz: 'Mening uyim',
  emoji: '🏠',
  color: const Color(0xFFAB47BC),
  reading: const ReadingContent(
    text: 'My house has 3 rooms. There is a kitchen, a bedroom, and a living room.',
    questions: [
      Question(
        prompt: 'How many rooms are there?',
        options: ['2', '3', '4', '5'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'Which room is in the house?',
        options: ['garage', 'kitchen', 'garden', 'office'],
        correctIndex: 1,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'There is a table and a chair in my room. I have a bed and a window.',
    questions: [
      Question(
        prompt: 'What items are in the room?',
        options: [
          'table and chair',
          'sofa and TV',
          'lamp and clock',
          'bookshelf and desk',
        ],
        correctIndex: 0,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Describe your house.',
    uzbekPrompt: 'Uyingizni tasvirlab bering.',
    minSentences: 4,
    suggestedKeywords: ['house', 'room', 'kitchen', 'bedroom', 'living room'],
    sampleAnswer:
        'My house is not big. It has three rooms. '
        'My bedroom is small but cozy. There is a kitchen and a living room.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Describe your room.',
    uzbekPrompt: 'Xonangizni tasvirlang.',
    modelAnswer: 'My room is small. There is a bed and a table. I like my room.',
  ),
  vocabulary: const [
    VocabItem(english: 'House', uzbek: 'uy', emoji: '🏠'),
    VocabItem(english: 'Room', uzbek: 'xona', emoji: '🚪'),
    VocabItem(english: 'Kitchen', uzbek: 'oshxona', emoji: '🍳'),
    VocabItem(english: 'Bedroom', uzbek: 'yotoqxona', emoji: '🛏️'),
    VocabItem(english: 'Living room', uzbek: 'mehmonxona', emoji: '🛋️'),
    VocabItem(english: 'Bathroom', uzbek: 'hammom', emoji: '🛁'),
    VocabItem(english: 'Bed', uzbek: 'karavot', emoji: '🛏️'),
    VocabItem(english: 'Table', uzbek: 'stol', emoji: '🪑'),
    VocabItem(english: 'Yard', uzbek: 'hovli', emoji: '🏡'),
    VocabItem(english: 'Garden', uzbek: 'bog\'', emoji: '🌳'),
    VocabItem(english: 'Toilet', uzbek: 'hojatxona', emoji: '🚽'),
    VocabItem(english: 'Window', uzbek: 'deraza', emoji: '🪟'),
    VocabItem(english: 'Door', uzbek: 'eshik', emoji: '🚪'),
    VocabItem(english: 'Television', uzbek: 'televizor', emoji: '📺'),
  ],
);
