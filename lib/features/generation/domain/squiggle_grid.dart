import 'dart:math';
import 'dart:ui';
import 'package:squig/domain/models/level_spec.dart';

class SquiggleSegment {
  final Offset p1;
  final Offset? cp1; // Bezier control points for squiggly style
  final Offset? mid;
  final Offset? cp2;
  final Offset p2;
  final EdgeStyle style;

  SquiggleSegment({
    required this.p1,
    this.cp1,
    this.mid,
    this.cp2,
    required this.p2,
    required this.style,
  });

  void addToPath(Path path, {bool reverse = false}) {
    if (style == EdgeStyle.straight) {
      if (!reverse) {
        path.lineTo(p2.dx, p2.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      return;
    }

    if (style == EdgeStyle.squiggly && cp1 != null && mid != null && cp2 != null) {
      if (!reverse) {
        path.quadraticBezierTo(cp1!.dx, cp1!.dy, mid!.dx, mid!.dy);
        path.quadraticBezierTo(cp2!.dx, cp2!.dy, p2.dx, p2.dy);
      } else {
        path.quadraticBezierTo(cp2!.dx, cp2!.dy, mid!.dx, mid!.dy);
        path.quadraticBezierTo(cp1!.dx, cp1!.dy, p1.dx, p1.dy);
      }
    } else {
      // Angled or Border
      if (!reverse) {
        if (mid != null) path.lineTo(mid!.dx, mid!.dy);
        path.lineTo(p2.dx, p2.dy);
      } else {
        if (mid != null) path.lineTo(mid!.dx, mid!.dy);
        path.lineTo(p1.dx, p1.dy);
      }
    }
  }
}

class SquiggleGrid {
  final int rows;
  final int cols;
  final double width;
  final double height;
  final String seed;
  final EdgeStyle style;

  late List<List<SquiggleSegment>> horizontalSegments;
  late List<List<SquiggleSegment>> verticalSegments;

  SquiggleGrid({
    required this.rows,
    required this.cols,
    required this.width,
    required this.height,
    required this.seed,
    required this.style,
  }) {
    _generate();
  }

  void _generate() {
    final random = Random(seed.hashCode);
    final cellWidth = width / cols;
    final cellHeight = height / rows;

    horizontalSegments = List.generate(rows + 1, (r) => List.generate(cols, (c) {
      final p1 = Offset(c * cellWidth, r * cellHeight);
      final p2 = Offset((c + 1) * cellWidth, r * cellHeight);
      return _createSegment(p1, p2, random, horizontal: true, isBorder: r == 0 || r == rows);
    }));

    verticalSegments = List.generate(rows, (r) => List.generate(cols + 1, (c) {
      final p1 = Offset(c * cellWidth, r * cellHeight);
      final p2 = Offset(c * cellWidth, (r + 1) * cellHeight);
      return _createSegment(p1, p2, random, horizontal: false, isBorder: c == 0 || c == cols);
    }));
  }

  SquiggleSegment _createSegment(Offset p1, Offset p2, Random random, {required bool horizontal, required bool isBorder}) {
    if (isBorder || style == EdgeStyle.straight) {
      return SquiggleSegment(p1: p1, p2: p2, style: style);
    }

    final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    final length = (p2 - p1).distance;
    final amplitude = length * 0.15;
    final normal = horizontal ? Offset(0, 1) : Offset(-1, 0);
    final side = random.nextBool() ? 1 : -1;

    final offsetMid = Offset(
      mid.dx + normal.dx * amplitude * side,
      mid.dy + normal.dy * amplitude * side,
    );

    if (style == EdgeStyle.squiggly) {
      final cp1 = Offset(
        p1.dx + (offsetMid.dx - p1.dx) * 0.5 + normal.dx * amplitude * side * 0.5,
        p1.dy + (offsetMid.dy - p1.dy) * 0.5 + normal.dy * amplitude * side * 0.5,
      );

      final cp2 = Offset(
        p2.dx + (offsetMid.dx - p2.dx) * 0.5 + normal.dx * amplitude * side * 0.5,
        p2.dy + (offsetMid.dy - p2.dy) * 0.5 + normal.dy * amplitude * side * 0.5,
      );

      return SquiggleSegment(p1: p1, cp1: cp1, mid: offsetMid, cp2: cp2, p2: p2, style: style);
    } else {
      return SquiggleSegment(p1: p1, mid: offsetMid, p2: p2, style: style);
    }
  }

  Path getPiecePath(int r, int c) {
    final path = Path();
    final topLeft = horizontalSegments[r][c].p1;
    path.moveTo(topLeft.dx, topLeft.dy);

    horizontalSegments[r][c].addToPath(path, reverse: false);
    verticalSegments[r][c + 1].addToPath(path, reverse: false);
    horizontalSegments[r + 1][c].addToPath(path, reverse: true);
    verticalSegments[r][c].addToPath(path, reverse: true);
    
    path.close();
    return path;
  }
}
