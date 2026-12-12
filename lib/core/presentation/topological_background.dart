import 'dart:math';
import 'package:material_ui/material_ui.dart';

class TopologicalBackground extends StatefulWidget {
  final Color lineColor;
  const TopologicalBackground({super.key, required this.lineColor});

  @override
  State<TopologicalBackground> createState() => _TopologicalBackgroundState();
}

class _TopologicalBackgroundState extends State<TopologicalBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40), // Slower for smoother interpolation
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduce Motion freezes the drift; off-screen routes are already muted by TickerMode via vsync.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _TopoPainter(
            progress: _controller.value,
            color: widget.lineColor.withValues(alpha: 0.05),
          ),
          size: Size.infinite,
        );
      },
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
  bool shouldRepaint(_TopoPainter oldDelegate) => oldDelegate.progress != progress;
}
