import 'package:flutter/foundation.dart';

// Oyunun farklı aşamalarını temsil eden enum
enum GameStage {
  loading,
  showingNumbers, // Numaraların gösterildiği an
  awaitingInput, // Kullanıcının seçim yapmasının beklendiği an
  roundCorrect, // Tur doğru bittiğinde
  roundIncorrect, // Tur yanlış bittiğinde
  levelComplete, // Seviye başarıyla tamamlandığında
}

// Her seviyenin kendine özgü ayarlarını tutan sınıf
@immutable
class GameLevelConfig {
  final int gridSize; // Izgara boyutu (örn: 2 -> 2x2, 3 -> 3x3)
  final Duration revealDuration; // Sayıların ekranda kalma süresi
  final int requiredAnswers; // Her turda seçilmesi gereken doğru kart sayısı
  final int
      requiredProgress; // Seviyeyi tamamlamak için gereken ardışık doğru sayısı

  const GameLevelConfig({
    required this.gridSize,
    required this.revealDuration,
    required this.requiredAnswers,
    required this.requiredProgress,
  });

  // GÜNCELLEME: Seviye numarasına göre zorluk ayarlarını dinamik olarak oluşturan metot
  factory GameLevelConfig.fromLevel(int level) {
    if (level <= 5) {
      // EASY (Seviye 1-5)
      return const GameLevelConfig(
        gridSize: 2, // 2x2 = 4 kart
        revealDuration: Duration(seconds: 4), // 4 saniye gösterim
        requiredAnswers: 2, // 2 kart seçilecek
        requiredProgress: 4, // 4 doğru ilerleme gerekli
      );
    } else if (level <= 12) {
      // MEDIUM (Seviye 6-12)
      return const GameLevelConfig(
        gridSize: 3, // 3x3 = 9 kart
        revealDuration: Duration(seconds: 9), // 9 saniye gösterim
        requiredAnswers: 3, // 3 kart seçilecek
        requiredProgress: 9, // 9 doğru ilerleme gerekli
      );
    } else {
      // HARD (Seviye 13+)
      return const GameLevelConfig(
        gridSize: 4, // 4x4 = 16 kart
        revealDuration: Duration(seconds: 16), // 16 saniye gösterim
        requiredAnswers: 4, // 4 kart seçilecek
        requiredProgress: 16, // 16 doğru ilerleme gerekli
      );
    }
  }
}
