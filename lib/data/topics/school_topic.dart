import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final schoolTopic = Topic(
  id: 'school',
  title: 'My School',
  titleUz: 'Mening maktabim',
  emoji: '🏫',
  color: const Color(0xFF42A5F5),
  reading: const ReadingContent(
    text:
        'I go to school every day. My school is big. I have many friends. '
        'My favorite subject is English.',
    questions: [
      Question(
        prompt: 'What is the favorite subject?',
        options: ['Math', 'English', 'Science', 'Art'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'Is the school big or small?',
        options: ['big', 'small'],
        correctIndex: 0,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'I like my school and my teacher. My school has many classrooms.',
    questions: [
      Question(
        prompt: 'What does the school have?',
        options: ['a garden', 'many classrooms', 'a pool', 'a cafe'],
        correctIndex: 1,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write about your school in 4–5 sentences.',
    uzbekPrompt: 'Maktabingiz haqida 4-5 ta gap yozing.',
    minSentences: 4,
    suggestedKeywords: ['school', 'teacher', 'classmate', 'book', 'lesson'],
    sampleAnswer:
        'My school is big and beautiful. I have a kind teacher. '
        'I have many classmates. My favorite subject is English. I like my school.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Describe your classroom.',
    uzbekPrompt: 'Sinf xonangizni tasvirlab bering.',
    modelAnswer: 'My classroom is big. It has desks and chairs. There is a blackboard.',
  ),
  vocabulary: const [
    VocabItem(english: 'School', uzbek: 'maktab', emoji: '🏫'),
    VocabItem(english: 'Classroom', uzbek: 'sinf xonasi', emoji: '🏛️'),
    VocabItem(english: 'Teacher', uzbek: 'o\'qituvchi', emoji: '👩‍🏫'),
    VocabItem(english: 'Pupil', uzbek: 'o\'quvchi', emoji: '🧒'),
    VocabItem(english: 'Desk', uzbek: 'parta', emoji: '🪑'),
    VocabItem(english: 'Chair', uzbek: 'stul', emoji: '💺'),
    VocabItem(english: 'Book', uzbek: 'kitob', emoji: '📕'),
    VocabItem(english: 'Pencil', uzbek: 'qalam', emoji: '✏️'),
    VocabItem(english: 'Pen', uzbek: 'ruchka', emoji: '🖊️'),
    VocabItem(english: 'Classmate', uzbek: 'sinfdosh', emoji: '👥'),
    VocabItem(english: 'Blackboard', uzbek: 'doska', emoji: '🟫'),
    VocabItem(english: 'Hall', uzbek: 'zal', emoji: '🏟️'),
    VocabItem(english: 'Backpack', uzbek: 'ryukzak', emoji: '🎒'),
    VocabItem(english: 'Bag', uzbek: 'sumka', emoji: '👜'),
  ],
);
