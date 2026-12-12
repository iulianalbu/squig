import 'dart:math';
import 'package:material_ui/material_ui.dart';

// Static: an animated full-screen repaint cost a frame every vsync for ~3px/s of drift.
class TopologicalBackground extends StatelessWidget {
  final Color lineColor;
  const TopologicalBackground({super.key, required this.lineColor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TopoPainter(
        progress: 0,
        color: lineColor.withValues(alpha: 0.05),
      ),
      size: Size.infinite,
    );
  }
}

class _TopoPainter extends CustomPainter {
  final double progress;
  final Color color;

  _TopoPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = false; // Anti-aliasing can be expensive for many paths

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final angle = progress * 2 * pi;

    for (int i = 0; i < 3; i++) {
      final radiusBase = (size.width * 0.4) + (i * 100);
      final pulse = sin(angle + (i * 0.5)) * 20;
      final currentRadius = radiusBase + pulse;
      
      // OPTIMIZATION: Draw directly without save/rotate where possible
      // Using a simple offset calculation for the center drift
      final offset = Offset(
        centerX + cos(angle) * 20, 
        centerY + sin(angle) * 10
      );

      canvas.drawCircle(offset, currentRadius, paint);
    }
  }

  @override
  bool shouldRepaint(_TopoPainter oldDelegate) => oldDelegate.color != color;
}
