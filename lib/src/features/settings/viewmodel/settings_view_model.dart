import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/repositories/settings_repository.dart';

final settingsViewModelProvider = StateNotifierProvider<SettingsViewModel, bool>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return SettingsViewModel(repository);
});

class SettingsViewModel extends StateNotifier<bool> {
  final SettingsRepository _repository;

  SettingsViewModel(this._repository) : super(_repository.isSoundEnabled());

  Future<void> setSoundEnabled(bool isEnabled) async {
    await _repository.setSoundEnabled(isEnabled);
    state = isEnabled;
  }
}