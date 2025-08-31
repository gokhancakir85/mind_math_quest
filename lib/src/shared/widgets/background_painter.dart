
import 'dart:math';
import 'package:flutter/material.dart';

class BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha((255 * 0.03).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final random = Random(10); // Use a seed for a consistent pattern

    for (int i = 0; i < 15; i++) {
      final radius = random.nextDouble() * 150 + 50;
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
