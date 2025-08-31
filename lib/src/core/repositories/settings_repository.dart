
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/services/storage_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class SettingsRepository {
  static const String _settingsBoxName = 'settings';
  static const String _soundEnabledKey = 'sound_enabled';

  bool isSoundEnabled() {
    // Use the static getter from StorageService
    return StorageService.getValue(
      _settingsBoxName,
      _soundEnabledKey,
      defaultValue: true, // Sound is enabled by default
    ) ?? true; // Handle potential null from Hive
  }

  Future<void> setSoundEnabled(bool isEnabled) async {
    // Use the static setter from StorageService
    await StorageService.setValue(
      _settingsBoxName,
      _soundEnabledKey,
      isEnabled,
    );
  }
}
