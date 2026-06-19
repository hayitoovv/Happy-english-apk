import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _boxName = 'settings';
const _kOnboardingSeen = 'onboarding_seen';

class SettingsRepository {
  SettingsRepository(this._box);
  final Box _box;

  static Future<SettingsRepository> init() async {
    final box = await Hive.openBox(_boxName);
    return SettingsRepository(box);
  }

  bool get onboardingSeen => _box.get(_kOnboardingSeen, defaultValue: false);

  Future<void> markOnboardingSeen() =>
      _box.put(_kOnboardingSeen, true);

  Future<void> resetOnboarding() =>
      _box.put(_kOnboardingSeen, false);
}

final settingsRepositoryProvider = Provider<SettingsRepository>((_) {
  throw UnimplementedError('Override via ProviderScope in main()');
});
