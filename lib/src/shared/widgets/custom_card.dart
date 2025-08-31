import 'package:flutter/material.dart';
import 'package:mindmath_quest/src/core/services/sound_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A custom card widget for displaying categories and levels with a modern look.
class CustomCard extends ConsumerWidget {
  /// The title to display on the card.
  final String title;

  /// The progress to display on the card (e.g., "Level 5/20").
  final String progress;

  /// The icon to display in the background of the card.
  final IconData icon;

  /// The gradient to use for the card's background.
  final Gradient gradient;

  /// The callback to execute when the card is tapped.
  final VoidCallback onTap;

  /// Creates a new custom card.
  const CustomCard({
    super.key,
    required this.title,
    required this.progress,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  // Helper function to parse progress string like "Level 5/20"
  double _parseProgress(String progress) {
    try {
      final parts = progress.replaceAll('Level ', '').split('/');
      final current = double.parse(parts[0]);
      final total = double.parse(parts[1]);
      if (total == 0) return 0.0;
      return (current / total).clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final progressValue = _parseProgress(progress);

    return Card(
      elevation: 8.0,
      shadowColor: Colors.black.withAlpha((255 * 0.3).round()),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ref.read(soundServiceProvider).playClickSound();
          onTap();
        },
        borderRadius: BorderRadius.circular(24.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
          ),
          child: Stack(
            children: [
              // Background Icon
              Positioned(
                right: -25,
                bottom: -25,
                child: Icon(
                  icon,
                  size: 140,
                  color: Colors.white.withAlpha((255 * 0.1).round()),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              const Shadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(2, 2))
                            ]),
                        textAlign: TextAlign.start,
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            progress,
                            style: textTheme.bodyLarge?.copyWith(
                              color:
                                  Colors.white.withAlpha((255 * 0.9).round()),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progressValue,
                            minHeight: 8,
                            backgroundColor:
                                Colors.white.withAlpha((255 * 0.2).round()),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
