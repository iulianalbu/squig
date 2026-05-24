import 'dart:math';
import 'dart:ui';

class SquiggleSegment {
  final Offset p1;
  final Offset cp1;
  final Offset mid;
  final Offset cp2;
  final Offset p2;

  SquiggleSegment({
    required this.p1,
    required this.cp1,
    required this.mid,
    required this.cp2,
    required this.p2,
  });

  void addToPath(Path path, {bool reverse = false}) {
    if (!reverse) {
      // Assuming path already moved to p1 or we are appending
      path.quadraticBezierTo(cp1.dx, cp1.dy, mid.dx, mid.dy);
      path.quadraticBezierTo(cp2.dx, cp2.dy, p2.dx, p2.dy);
    } else {
      path.quadraticBezierTo(cp2.dx, cp2.dy, mid.dx, mid.dy);
      path.quadraticBezierTo(cp1.dx, cp1.dy, p1.dx, p1.dy);
    }
  }
}

class SquiggleGrid {
  final int rows;
  final int cols;
  final double width;
  final double height;
  final String seed;

  late List<List<SquiggleSegment>> horizontalSegments; // rows+1 x cols
  late List<List<SquiggleSegment>> verticalSegments;   // rows x cols+1

  SquiggleGrid({
    required this.rows,
    required this.cols,
    required this.width,
    required this.height,
    required this.seed,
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
    final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    
    if (isBorder) {
      return SquiggleSegment(p1: p1, cp1: p1, mid: mid, cp2: p2, p2: p2);
    }

    final length = (p2 - p1).distance;
    final amplitude = length * 0.15;
    final normal = horizontal ? Offset(0, 1) : Offset(-1, 0);
    final side = random.nextBool() ? 1 : -1;

    final cp1 = Offset(
      p1.dx + (mid.dx - p1.dx) * 0.5 + normal.dx * amplitude * side * random.nextDouble(),
      p1.dy + (mid.dy - p1.dy) * 0.5 + normal.dy * amplitude * side * random.nextDouble(),
    );

    final cp2 = Offset(
      p2.dx + (mid.dx - p2.dx) * 0.5 + normal.dx * amplitude * side * random.nextDouble(),
      p2.dy + (mid.dy - p2.dy) * 0.5 + normal.dy * amplitude * side * random.nextDouble(),
    );

    return SquiggleSegment(p1: p1, cp1: cp1, mid: mid, cp2: cp2, p2: p2);
  }

  Path getPiecePath(int r, int c) {
    final path = Path();
    
    // Start at top-left
    final topLeft = horizontalSegments[r][c].p1;
    path.moveTo(topLeft.dx, topLeft.dy);

    // Top (left to right)
    horizontalSegments[r][c].addToPath(path, reverse: false);
    // Right (top to bottom)
    verticalSegments[r][c + 1].addToPath(path, reverse: false);
    // Bottom (right to left)
    horizontalSegments[r + 1][c].addToPath(path, reverse: true);
    // Left (bottom to top)
    verticalSegments[r][c].addToPath(path, reverse: true);
    
    path.close();
    return path;
  }
}
