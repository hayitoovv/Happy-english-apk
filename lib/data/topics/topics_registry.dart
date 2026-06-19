import '../../shared/models/topic.dart';
import 'family_topic.dart';
import 'school_topic.dart';
import 'daily_routines_topic.dart';
import 'food_topic.dart';
import 'house_topic.dart';
import 'animals_topic.dart';
import 'weather_topic.dart';
import 'clothes_topic.dart';

final List<Topic> allTopics = [
  familyTopic,
  schoolTopic,
  dailyRoutinesTopic,
  foodTopic,
  houseTopic,
  animalsTopic,
  weatherTopic,
  clothesTopic,
];

Topic? findTopicById(String id) {
  for (final t in allTopics) {
    if (t.id == id) return t;
  }
  return null;
}
