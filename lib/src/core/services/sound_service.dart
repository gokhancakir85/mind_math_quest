// lib/src/core/services/sound_service.dart

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // EKLENDİ
import 'package:mindmath_quest/src/core/repositories/settings_repository.dart';

// EKLENDİ: SoundService için yeni provider'ımız
final soundServiceProvider = Provider<SoundService>((ref) {
  // SettingsRepository'nin provider'ını dinle ve SoundService'e parametre olarak geç.
  final settingsRepository = ref.watch(settingsRepositoryProvider);
  return SoundService(settingsRepository);
});

class SoundService {
  // DEĞİŞTİ: Artık private bir repository'miz var.
  final SettingsRepository _repository;
  // DEĞİŞTİ: Constructor, repository'i dışarıdan alacak şekilde güncellendi.
  SoundService(this._repository);

  static final AudioPlayer _player = AudioPlayer();

  // Asset paths
  static const String clickSoundPath = 'sounds/click.mp3';
  static const String correctSoundPath = 'sounds/correct.mp3';
  static const String incorrectSoundPath = 'sounds/incorrect.mp3';

  // init metodu uygulamanın başında bir kez çağrıldığı için static kalabilir.
  static Future<void> init() async {
    await _player.setReleaseMode(ReleaseMode.stop);
    final audioCache = AudioCache(prefix: 'assets/');
    await audioCache.loadAll([
      clickSoundPath,
      correctSoundPath,
      incorrectSoundPath,
    ]);
  }

  // DEĞİŞTİ: Metotlar artık static değil ve _repository'i kullanıyor.
  void playClickSound() {
    if (!_repository.isSoundEnabled()) return;
    _player.play(AssetSource(clickSoundPath));
  }

  void playCorrectSound() {
    if (!_repository.isSoundEnabled()) return;
    _player.play(AssetSource(correctSoundPath));
  }

  void playIncorrectSound() {
    if (!_repository.isSoundEnabled()) return;
    _player.play(AssetSource(incorrectSoundPath));
  }
}
