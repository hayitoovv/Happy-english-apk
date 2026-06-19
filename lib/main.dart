import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/storage/progress_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progressRepo = await ProgressRepository.init();


  runApp(
    ProviderScope(
      overrides: [
        progressRepositoryProvider.overrideWithValue(progressRepo),
      ],
      child: const EnglishKidsApp(),
    ),
  );
}
