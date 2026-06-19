import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final familyTopic = Topic(
  id: 'family',
  title: 'My Family',
  titleUz: 'Mening oilam',
  emoji: '👨‍👩‍👧‍👦',
  color: const Color(0xFFFF7043),
  reading: const ReadingContent(
    text:
        'Hello! My name is Ali. I have a big family. My father is a teacher. '
        'My mother is a doctor. I have one brother and one sister. '
        'We are very happy.',
    questions: [
      Question(
        prompt: 'How many people are in Ali\'s family?',
        options: ['3', '4', '5', '6'],
        correctIndex: 2,
      ),
      Question(
        prompt: 'What is his mother\'s job?',
        options: ['teacher', 'doctor', 'engineer', 'farmer'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'Does Ali have a sister?',
        options: ['Yes, he does.', 'No, he doesn\'t.'],
        correctIndex: 0,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'This is my family. My dad is tall. My mom is kind. I love my family.',
    questions: [
      Question(
        prompt: 'Who is tall?',
        options: ['mom', 'dad', 'sister', 'brother'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'Who is kind?',
        options: ['dad', 'brother', 'mom', 'sister'],
        correctIndex: 2,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write 5 sentences about your family.',
    uzbekPrompt: 'Oilangiz haqida 5 ta gap yozing.',
    minSentences: 5,
    suggestedKeywords: ['family', 'mother', 'father', 'brother', 'sister', 'love'],
    sampleAnswer:
        'My name is Aziz. I have a small family. My father works at a school. '
        'My mother is a doctor. I love my family very much.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Talk about your family.',
    uzbekPrompt: 'Oilangiz haqida gapiring.',
    modelAnswer: 'This is my mother. She is kind. My father is a teacher. I have a brother.',
  ),
  vocabulary: const [
    VocabItem(english: 'Father', uzbek: 'ota', emoji: '👨'),
    VocabItem(english: 'Mother', uzbek: 'ona', emoji: '👩'),
    VocabItem(english: 'Parents', uzbek: 'ota-ona', emoji: '👫'),
    VocabItem(english: 'Brother', uzbek: 'aka / uka', emoji: '👦'),
    VocabItem(english: 'Sister', uzbek: 'opa / singil', emoji: '👧'),
    VocabItem(english: 'Siblings', uzbek: 'aka-uka, opa-singil', emoji: '🧒'),
    VocabItem(english: 'Grandfather', uzbek: 'bobo', emoji: '👴'),
    VocabItem(english: 'Grandmother', uzbek: 'buvi', emoji: '👵'),
    VocabItem(english: 'Grandparents', uzbek: 'bobo-buvi', emoji: '👵👴'),
    VocabItem(english: 'Uncle', uzbek: 'amaki / tog\'a', emoji: '🧔'),
    VocabItem(english: 'Aunt', uzbek: 'xola / amma', emoji: '👩‍🦰'),
    VocabItem(english: 'Cousin', uzbek: 'jiyan', emoji: '🧑'),
    VocabItem(english: 'Niece', uzbek: 'qiz jiyan', emoji: '👧'),
    VocabItem(english: 'Family', uzbek: 'oila', emoji: '👨‍👩‍👧‍👦'),
  ],
);
