import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Colors;

class MovingBackground extends Component {
  final Vector2 puzzleSize;
  late Vector2 position;
  late Vector2 velocity;
  final double radius = 80;

  MovingBackground({required this.puzzleSize});

  @override
  Future<void> onLoad() async {
    position = Vector2(puzzleSize.x / 2, puzzleSize.y / 2);
    velocity = Vector2(150, 100);
  }

  @override
  void update(double dt) {
    position += velocity * dt;

    // Bounce off the puzzle boundaries
    if (position.x - radius < 0) {
      position.x = radius;
      velocity.x *= -1;
    } else if (position.x + radius > puzzleSize.x) {
      position.x = puzzleSize.x - radius;
      velocity.x *= -1;
    }

    if (position.y - radius < 0) {
      position.y = radius;
      velocity.y *= -1;
    } else if (position.y + radius > puzzleSize.y) {
      position.y = puzzleSize.y - radius;
      velocity.y *= -1;
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw background color
    final bgPaint = Paint()..color = const Color(0xFF121212);
    canvas.drawRect(Rect.fromLTWH(0, 0, puzzleSize.x, puzzleSize.y), bgPaint);

    // Draw the "DVD" bouncing block
    final blockPaint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    
    canvas.drawCircle(position.toOffset(), radius, blockPaint);

    // Draw some grid reference lines to help see the "window" shift
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    
    for (double x = 0; x <= puzzleSize.x; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, puzzleSize.y), linePaint);
    }
    for (double y = 0; y <= puzzleSize.y; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(puzzleSize.x, y), linePaint);
    }
  }
}
