import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/services/sound_service.dart';

class FeedbackScreen extends ConsumerWidget {
  final String message;
  final IconData icon;
  final Color color;
  final String buttonText;
  final VoidCallback onButtonPressed;

  const FeedbackScreen({
    super.key,
    required this.message,
    required this.icon,
    required this.color,
    required this.buttonText,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 120),
          const SizedBox(height: 24),
          Text(
            message,
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {
              ref.read(soundServiceProvider).playClickSound();
              onButtonPressed();
            },
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}
