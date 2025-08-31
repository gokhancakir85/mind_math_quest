import 'package:flutter/material.dart';
import 'package:mindmath_quest/src/core/theme/app_theme.dart';

class GameProgressBar extends StatelessWidget {
  final int currentProgress;
  final int maxProgress;

  const GameProgressBar({
    super.key,
    required this.currentProgress,
    required this.maxProgress,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24, // Yükseklik
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(maxProgress, (index) {
          final bool isCompleted = index < currentProgress;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 2.0),
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.correctColor
                    : AppTheme.secondaryColor.withAlpha(150),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}
