import 'package:flutter/material.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/question.dart';
import '../../shared/models/skill_content.dart';
import '../../shared/models/vocab_item.dart';

final animalsTopic = Topic(
  id: 'animals',
  title: 'Animals',
  titleUz: 'Hayvonlar',
  emoji: '🐾',
  color: const Color(0xFF8D6E63),
  reading: const ReadingContent(
    text: 'I like animals. My favorite animal is a dog. It is friendly.',
    questions: [
      Question(
        prompt: 'What is his favorite animal?',
        options: ['cat', 'dog', 'bird', 'horse'],
        correctIndex: 1,
      ),
      Question(
        prompt: 'Is it friendly?',
        options: ['Yes', 'No'],
        correctIndex: 0,
      ),
    ],
  ),
  listening: const ListeningContent(
    script: 'The cat is small. The dog is big. The horse is very big.',
    questions: [
      Question(
        prompt: 'Which animal is big?',
        options: ['cat', 'dog', 'bird', 'fish'],
        correctIndex: 1,
      ),
    ],
  ),
  writing: const WritingTask(
    prompt: 'Write about your favorite animal.',
    uzbekPrompt: 'Yoqtirgan hayvoningiz haqida yozing.',
    minSentences: 4,
    suggestedKeywords: ['animal', 'favorite', 'small', 'big', 'friendly'],
    sampleAnswer:
        'My favorite animal is a cat. It is small and fluffy. '
        'My cat\'s name is Mushuk. I love her very much.',
  ),
  speaking: const SpeakingTask(
    prompt: 'Describe an animal.',
    uzbekPrompt: 'Hayvonni tasvirlab bering.',
    modelAnswer: 'This is a dog. It is brown and friendly. It likes to play.',
  ),
  vocabulary: const [
    VocabItem(english: 'Dog', uzbek: 'it', emoji: '🐶'),
    VocabItem(english: 'Cat', uzbek: 'mushuk', emoji: '🐱'),
    VocabItem(english: 'Kitten', uzbek: 'mushukcha', emoji: '🐈'),
    VocabItem(english: 'Bird', uzbek: 'qush', emoji: '🐦'),
    VocabItem(english: 'Fish', uzbek: 'baliq', emoji: '🐟'),
    VocabItem(english: 'Horse', uzbek: 'ot', emoji: '🐴'),
    VocabItem(english: 'Cow', uzbek: 'sigir', emoji: '🐄'),
    VocabItem(english: 'Rabbit', uzbek: 'quyon', emoji: '🐰'),
    VocabItem(english: 'Lion', uzbek: 'sher', emoji: '🦁'),
    VocabItem(english: 'Monkey', uzbek: 'maymun', emoji: '🐵'),
    VocabItem(english: 'Goose', uzbek: 'g\'oz', emoji: '🦢'),
    VocabItem(english: 'Duck', uzbek: 'o\'rdak', emoji: '🦆'),
    VocabItem(english: 'Hen', uzbek: 'tovuq', emoji: '🐔'),
    VocabItem(english: 'Giraffe', uzbek: 'jirafa', emoji: '🦒'),
    VocabItem(english: 'Snake', uzbek: 'ilon', emoji: '🐍'),
  ],
);
