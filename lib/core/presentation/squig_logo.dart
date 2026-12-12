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
      child: CustomPaint(painter: SquigLogoPainter(color: color)),
    );
  }
}

/// An S drawn across three stacked puzzle tiles; the bottom tile is slid out
/// of place, so the S is one move away from being solved.
class SquigLogoPainter extends CustomPainter {
  final Color color;
  SquigLogoPainter({required this.color});

  // Geometry in unit space (0..1), scaled to the shortest side.
  static const double _left = 0.05;
  static const double _right = 0.79;
  static const double _top = 0.07;
  static const double _gap = 0.03;
  static const double _tileH = (0.86 - 2 * _gap) / 3;
  static const Offset _shift = Offset(0.12, 0); // the unsolved bottom tile

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - u) / 2, (size.height - u) / 2);
    canvas.scale(u);

    final y0 = _top + _tileH / 2;
    final y1 = y0 + _tileH + _gap;
    final y2 = y1 + _tileH + _gap;
    final r = (y1 - y0) / 2;
    const l = 0.18, rx = 0.66;

    // Rounded S: top bar, left turn, middle bar, right turn, bottom bar.
    final s = Path()
      ..moveTo(rx, y0)
      ..lineTo(l + r, y0)
      ..arcToPoint(
        Offset(l + r, y1),
        radius: Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(rx - r, y1)
      ..arcToPoint(Offset(rx - r, y2), radius: Radius.circular(r))
      ..lineTo(l, y2);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.085
      ..strokeCap = StrokeCap.round;
    final glow = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.15
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.03);
    final tileFill = Paint()..color = color.withValues(alpha: 0.07);
    final tileEdge = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.016;

    for (var i = 0; i < 3; i++) {
      final cell = Rect.fromLTWH(
        _left,
        _top + i * (_tileH + _gap),
        _right - _left,
        _tileH,
      );
      final tile = RRect.fromRectAndRadius(
        cell.shift(i == 2 ? _shift : Offset.zero),
        const Radius.circular(0.05),
      );
      canvas.drawRRect(tile, tileFill);
      canvas.drawRRect(tile, tileEdge);
    }

    // The S is split where it crosses the seam above the bottom tile: the
    // aligned part stays whole, the bottom slice moves with its tile. Splitting
    // the path (not clipping) lets both broken ends keep round caps and glow.
    final seam = _top + 2 * _tileH + 1.5 * _gap;
    final m = s.computeMetrics().single;
    var d = 0.0;
    while (d < m.length && m.getTangentForOffset(d)!.position.dy < seam) {
      d += 0.002;
    }
    for (final (part, offset) in [
      (m.extractPath(0, d), Offset.zero),
      (m.extractPath(d, m.length), _shift),
    ]) {
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.drawPath(part, glow);
      canvas.drawPath(part, stroke);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SquigLogoPainter oldDelegate) => oldDelegate.color != color;
}
