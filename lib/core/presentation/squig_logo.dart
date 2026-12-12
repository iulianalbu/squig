import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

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

/// One game tile crossed by a single glowing S-curve, set in faint contour
/// lines; the line runs out into ghosted neighbour tiles on both sides.
class SquigLogoPainter extends CustomPainter {
  final Color color;
  SquigLogoPainter({required this.color});

  // Geometry in unit space (0..1), scaled to the shortest side.
  static const double _t0 = 0.12, _t1 = 0.88; // hero tile bounds
  static const double _gap = 0.035; // seam to the neighbour tiles
  static const double _yIn = 0.28, _yOut = 0.72; // entry/exit heights
  static const double _end = 0.05; // line ends, inside the neighbour tiles
  static const double _stroke = 0.1;

  // Point and unit normal on the S (a cubic, horizontal at both ends).
  static const _p0 = Offset(_end, _yIn), _p1 = Offset(0.6, _yIn);
  static const _p2 = Offset(0.4, _yOut), _p3 = Offset(1 - _end, _yOut);
  static Offset _at(double t) {
    final m = 1 - t;
    return _p0 * (m * m * m) +
        _p1 * (3 * m * m * t) +
        _p2 * (3 * m * t * t) +
        _p3 * (t * t * t);
  }

  static Offset _normal(double t) {
    final m = 1 - t;
    final d =
        (_p1 - _p0) * (3 * m * m) +
        (_p2 - _p1) * (6 * m * t) +
        (_p3 - _p2) * (3 * t * t);
    return Offset(-d.dy, d.dx) / d.distance;
  }

  /// The S offset sideways by [d]: a true parallel, like an elevation line.
  static Path _parallel(double d) {
    final path = Path();
    for (var i = 0; i <= 64; i++) {
      final t = i / 64;
      final q = _at(t) + _normal(t) * d;
      i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide;
    final detailed = u >= 40; // ghosts and contours only add mush when tiny
    canvas.save();
    canvas.translate((size.width - u) / 2, (size.height - u) / 2);
    canvas.scale(u);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.016, 1.2 / u); // keep >=1.2px when tiny
    const radius = Radius.circular(0.12);
    final tile = RRect.fromLTRBR(_t0, _t0, _t1, _t1, radius);

    // Ghosted neighbours: only their inner edges show, where the line lands.
    if (detailed) {
      final ghost = Paint()..color = color.withValues(alpha: 0.05);
      final ghostEdge = Paint.from(edge)..color = color.withValues(alpha: 0.22);
      for (final dx in [-(_t1 - _t0 + _gap), _t1 - _t0 + _gap]) {
        final r = tile.shift(Offset(dx, 0));
        canvas.save();
        canvas.clipRect(const Rect.fromLTRB(0, 0, 1, 1));
        canvas.drawRRect(r, ghost);
        canvas.drawRRect(r, ghostEdge);
        canvas.restore();
      }
    }

    canvas.drawRRect(tile, Paint()..color = const Color(0xFF0D1515));
    canvas.drawRRect(tile, Paint()..color = color.withValues(alpha: 0.07));

    if (detailed) {
      canvas.save();
      canvas.clipRRect(tile);
      final contour = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.018;
      for (final d in const [-0.26, -0.14, 0.14, 0.26]) {
        canvas.drawPath(_parallel(d), contour);
      }
      canvas.restore();
    }
    canvas.drawRRect(
      tile,
      Paint.from(edge)..color = color.withValues(alpha: 0.6),
    );

    // The line runs on into the neighbours and stops just inside them.
    final line = _parallel(0);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = detailed
          ? _stroke
          : _stroke *
                1.3 // bolder when tiny
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      line,
      Paint.from(stroke)
        ..color = color.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.012),
    );
    canvas.drawPath(line, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SquigLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
