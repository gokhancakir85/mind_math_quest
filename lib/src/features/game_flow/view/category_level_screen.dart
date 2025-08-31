import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/constants/app_constants.dart';
import 'package:mindmath_quest/src/core/repositories/user_progress_repository.dart';
import 'package:mindmath_quest/src/core/services/sound_service.dart';
import 'package:mindmath_quest/src/core/theme/app_theme.dart';
import 'package:mindmath_quest/src/features/game_find_pairs/view/find_pairs_screen.dart';
import 'package:mindmath_quest/src/features/game_logic_puzzle/view/logic_puzzle_grid_screen.dart';
import 'package:mindmath_quest/src/features/game_math_memory/view/math_memory_chain_screen.dart';

class CategoryLevelScreen extends ConsumerWidget {
  final String categoryId;
  const CategoryLevelScreen({super.key, required this.categoryId});

  // Belirtilen kategori ID'sine göre uygun oyun ekranını döndüren yardımcı metot
  Widget _getGameScreenForCategory(String categoryId, int level) {
    switch (categoryId) {
      case AppConstants.mathMemoryChainId:
        return MathMemoryChainScreen(level: level);
      case AppConstants.logicPuzzleGridId:
        return LogicPuzzleGridScreen(level: level);
      case AppConstants.findPairsGameId:
        return FindPairsScreen(level: level);
      default:
        return const Scaffold(body: Center(child: Text('Oyun bulunamadı!')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProgressAsync = ref.watch(userProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zorluk Seç'),
      ),
      body: userProgressAsync.when(
        data: (userProgress) {
          final completedLevel = userProgress.completedLevels[categoryId] ?? 0;

          // Seviye tamamlama gereksinimleri
          const int easyUnlock = 0;
          const int mediumUnlock =
              5; // Orta seviye için 5. seviyeyi bitirmiş olmalı
          const int hardUnlock =
              12; // Zor seviye için 12. seviyeyi bitirmiş olmalı

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DifficultyCard(
                  title: 'KOLAY',
                  subtitle: 'Seviye 1-5',
                  isUnlocked: completedLevel >= easyUnlock,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              _getGameScreenForCategory(categoryId, 1),
                        ));
                  },
                ),
                const SizedBox(height: 24),
                _DifficultyCard(
                  title: 'ORTA',
                  subtitle: 'Seviye 6-12',
                  isUnlocked: completedLevel >= mediumUnlock,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              _getGameScreenForCategory(categoryId, 6),
                        ));
                  },
                ),
                const SizedBox(height: 24),
                _DifficultyCard(
                  title: 'ZOR',
                  subtitle: 'Seviye 13+',
                  isUnlocked: completedLevel >= hardUnlock,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              _getGameScreenForCategory(categoryId, 13),
                        ));
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Hata: $error')),
      ),
    );
  }
}

// Zorluk seviyesi kartları için özel bir widget
class _DifficultyCard extends ConsumerWidget {
  final String title;
  final String subtitle;
  final bool isUnlocked;
  final VoidCallback onTap;

  const _DifficultyCard({
    required this.title,
    required this.subtitle,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = isUnlocked
        ? AppTheme.secondaryColor
        : AppTheme.secondaryColor.withOpacity(0.5);
    final icon = isUnlocked ? Icons.play_circle_fill_outlined : Icons.lock;

    return InkWell(
      onTap: isUnlocked
          ? () {
              ref.read(soundServiceProvider).playClickSound();
              onTap();
            }
          : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isUnlocked ? Colors.white : Colors.white54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isUnlocked ? Colors.white70 : Colors.white38,
                  ),
                ),
              ],
            ),
            Icon(icon,
                size: 50,
                color: isUnlocked ? AppTheme.accentColor : Colors.white24),
          ],
        ),
      ),
    );
  }
}
