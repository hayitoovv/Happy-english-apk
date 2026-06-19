import 'package:flutter/material.dart';
import 'skill_content.dart';
import 'vocab_item.dart';

class Topic {
  final String id;
  final String title;
  final String titleUz;
  final String emoji;
  final Color color;
  final ReadingContent reading;
  final ListeningContent listening;
  final WritingTask writing;
  final SpeakingTask speaking;
  final List<VocabItem> vocabulary;

  const Topic({
    required this.id,
    required this.title,
    required this.titleUz,
    required this.emoji,
    required this.color,
    required this.reading,
    required this.listening,
    required this.writing,
    required this.speaking,
    required this.vocabulary,
  });
}
