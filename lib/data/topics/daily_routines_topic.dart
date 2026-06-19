import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final dailyRoutinesTopic = Topic(
  id: 'daily_routines',
  title: 'Daily Routines',
  titleUz: 'Kundalik ishlar',
  emoji: '⏰',
  color: const Color(0xFF66BB6A),
  reading: const ReadingContent(
    text:
        'I wake up at 7 o\'clock. I brush my teeth. I go to school. '
        'I do my homework in the evening.',
    questions: [
      Question(
        prompt: 'What time does he wake up?',
        options: ['6 o\'clock', '7 o\'clock', '8 o\'clock', '9 o\'clock'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'When does he do homework?',
        options: ['morning', 'afternoon', 'evening', 'night'],
        correctIndex: 2,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'I wake up, eat breakfast, and go to school. I play with my friends.',
    questions: [
      Question(
        prompt: 'What does he do first?',
        options: ['eats breakfast', 'wakes up', 'goes to school', 'plays'],
        correctIndex: 1,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write your daily routine (5 sentences).',
    uzbekPrompt: 'Kundalik ishlaringizni yozing (5 ta gap).',
    minSentences: 5,
    suggestedKeywords: ['wake up', 'brush', 'breakfast', 'school', 'homework'],
    sampleAnswer:
        'I wake up at 7 o\'clock. I brush my teeth and wash my face. '
        'I eat breakfast with my family. I go to school at 8 o\'clock. '
        'In the evening I do my homework.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Tell your daily routine.',
    uzbekPrompt: 'Kundalik tartibingizni ayting.',
    modelAnswer: 'In the morning I wake up. I eat breakfast. Then I go to school.',
  ),
  vocabulary: const [
    VocabItem(english: 'Wake up', uzbek: 'uyg\'onmoq', emoji: '🌅'),
    VocabItem(english: 'Brush teeth', uzbek: 'tish yuvmoq', emoji: '🪥'),
    VocabItem(english: 'Eat breakfast', uzbek: 'nonushta qilmoq', emoji: '🍳'),
    VocabItem(english: 'Go to school', uzbek: 'maktabga bormoq', emoji: '🎒'),
    VocabItem(english: 'Do homework', uzbek: 'uy vazifasini qilmoq', emoji: '📝'),
    VocabItem(english: 'Sleep', uzbek: 'uxlash', emoji: '😴'),
    VocabItem(english: 'Wash face', uzbek: 'yuz yuvmoq', emoji: '🧼'),
    VocabItem(english: 'Wash hands', uzbek: 'qo\'l yuvmoq', emoji: '🧴'),
    VocabItem(english: 'Make the bed', uzbek: 'o\'rinni yig\'ish', emoji: '🛏️'),
    VocabItem(english: 'Comb hair', uzbek: 'soch taramoq', emoji: '💇'),
    VocabItem(english: 'Do exercise', uzbek: 'mashq qilmoq', emoji: '🏃'),
    VocabItem(english: 'Watch TV', uzbek: 'televizor ko\'rmoq', emoji: '📺'),
    VocabItem(english: 'Listen to music', uzbek: 'musiqa tinglamoq', emoji: '🎧'),
    VocabItem(english: 'Go to the cinema', uzbek: 'kinoga bormoq', emoji: '🎬'),
  ],
);
