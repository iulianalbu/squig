import 'package:flutter/material.dart';

class SquigLogo extends StatelessWidget {
  final double size;
  final Color color;

  const SquigLogo({
    super.key,
    this.size = 40,
    this.color = const Color(0xFF00DDDD),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoPainter(color: color),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color color;
  _LogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.15
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    final w = size.width;
    final h = size.height;

    // A geometric "S" shape that looks like a squiggle interlocking a square
    path.moveTo(w * 0.2, h * 0.8);
    path.lineTo(w * 0.8, h * 0.8);
    path.lineTo(w * 0.8, h * 0.2);
    path.lineTo(w * 0.2, h * 0.2);
    path.lineTo(w * 0.2, h * 0.5);
    path.lineTo(w * 0.8, h * 0.5);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
    
    // Add a dot at the end for a high-tech finish
    canvas.drawCircle(Offset(w * 0.8, h * 0.5), size.width * 0.06, Paint()..color = color);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
