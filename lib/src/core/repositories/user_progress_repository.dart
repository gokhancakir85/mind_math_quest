// lib/src/core/repositories/user_progress_repository.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/services/storage_service.dart';
// DOĞRU MODELİ IMPORT EDİYORUZ
import 'package:mindmath_quest/src/models/user_progress.dart';

/// Provider for the UserProgressRepository.
final userProgressRepositoryProvider = Provider<UserProgressRepository>((ref) {
  return UserProgressRepository();
});

/// A repository for managing user progress data.
class UserProgressRepository {
  // Artık tek bir anahtarımız var, tüm ilerleme bu anahtar altında saklanacak.
  static const String _userProgressKey = 'user_progress_data';

  /// Gets the entire user progress object from storage.
  /// If no progress exists, it creates a default one.
  UserProgress getUserProgress() {
    // Hive'dan UserProgress nesnesini istiyoruz.
    final data = StorageService.getValue<UserProgress>(
      StorageService.userProgressBoxName,
      _userProgressKey,
    );

    // Eğer veri yoksa (uygulama ilk kez açılıyorsa), boş bir nesne oluşturup döndür.
    if (data == null) {
      return UserProgress(completedLevels: {}, highScores: {});
    }
    return data;
  }

  /// Gets the completed level for a specific category.
  int getCompletedLevelForCategory(String categoryId) {
    final progress = getUserProgress();
    return progress.completedLevels[categoryId] ?? 0;
  }

  /// Updates the completed level for a category.
  /// It only updates if the new level is higher than the existing one.
  Future<void> updateLevelForCategory(String categoryId, int newLevel) async {
    final currentProgress = getUserProgress();
    final currentLevel = currentProgress.completedLevels[categoryId] ?? 0;

    if (newLevel > currentLevel) {
      // Mevcut ilerleme map'ini kopyala ve güncelle
      final newCompletedLevels =
          Map<String, int>.from(currentProgress.completedLevels);
      newCompletedLevels[categoryId] = newLevel;

      // Güncellenmiş map ile yeni bir UserProgress nesnesi oluştur
      final updatedProgress = UserProgress(
        completedLevels: newCompletedLevels,
        highScores: currentProgress.highScores, // High scores'u koru
      );

      // Yeni nesneyi Hive'a kaydet
      await StorageService.setValue(
        StorageService.userProgressBoxName,
        _userProgressKey,
        updatedProgress,
      );
    }
  }
}

// Provider to fetch the initial user progress data.
// Bu provider artık doğrudan UserProgress nesnesini döndürecek.
final userProgressProvider = FutureProvider<UserProgress>((ref) async {
  final repository = ref.watch(userProgressRepositoryProvider);
  // Repository'den doğrudan UserProgress nesnesini alıyoruz.
  return repository.getUserProgress();
});
