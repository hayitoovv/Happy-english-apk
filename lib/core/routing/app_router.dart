import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/topic/topic_screen.dart';
import '../../features/vocabulary/vocabulary_screen.dart';
import '../../features/reading/reading_screen.dart';
import '../../features/writing/writing_screen.dart';
import '../../features/listening/listening_screen.dart';
import '../../features/speaking/speaking_screen.dart';
import '../../features/game/game_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import '../../features/register/register_screen.dart';
import '../../features/author/author_screen.dart';
import '../../features/intro/intro_screen.dart';
import '../../data/topics/topics_registry.dart';

GoRouter buildAppRouter() => GoRouter(
  initialLocation: '/intro',
  routes: [
    GoRoute(
      path: '/intro',
      builder: (_, _) => const IntroScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (_, _) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (_, _) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (_, _) => const HomeScreen(),
    ),
    GoRoute(
      path: '/author',
      builder: (_, _) => const AuthorScreen(),
    ),
    GoRoute(
      path: '/topic/:id',
      builder: (ctx, state) {
        final topic = findTopicById(state.pathParameters['id']!);
        if (topic == null) return const _NotFound();
        return TopicScreen(topic: topic);
      },
      routes: [
        GoRoute(
          path: 'vocabulary',
          builder: (ctx, state) {
            final topic = findTopicById(state.pathParameters['id']!);
            if (topic == null) return const _NotFound();
            return VocabularyScreen(topic: topic);
          },
        ),
        GoRoute(
          path: 'reading',
          builder: (ctx, state) {
            final topic = findTopicById(state.pathParameters['id']!);
            if (topic == null) return const _NotFound();
            return ReadingScreen(topic: topic);
          },
        ),
        GoRoute(
          path: 'writing',
          builder: (ctx, state) {
            final topic = findTopicById(state.pathParameters['id']!);
            if (topic == null) return const _NotFound();
            return WritingScreen(topic: topic);
          },
        ),
        GoRoute(
          path: 'listening',
          builder: (ctx, state) {
            final topic = findTopicById(state.pathParameters['id']!);
            if (topic == null) return const _NotFound();
            return ListeningScreen(topic: topic);
          },
        ),
        GoRoute(
          path: 'speaking',
          builder: (ctx, state) {
            final topic = findTopicById(state.pathParameters['id']!);
            if (topic == null) return const _NotFound();
            return SpeakingScreen(topic: topic);
          },
        ),
        GoRoute(
          path: 'game',
          builder: (ctx, state) {
            final topic = findTopicById(state.pathParameters['id']!);
            if (topic == null) return const _NotFound();
            return GameScreen(topic: topic);
          },
        ),
      ],
    ),
  ],
);

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Topilmadi')),
      body: const Center(child: Text('Bunday mavzu topilmadi')),
    );
  }
}
