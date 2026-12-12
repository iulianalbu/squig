import 'dart:math';
import 'dart:ui';
import 'package:fast_noise/fast_noise.dart';
import 'package:squig/domain/models/level_spec.dart';

class Attractor {
  final Offset center;
  final double strength;
  final double sigma;

  Attractor({required this.center, required this.strength, required this.sigma});

  double getValue(double x, double y) {
    final dx = x - center.dx;
    final dy = y - center.dy;
    final distSq = dx * dx + dy * dy;
    return strength * exp(-distSq / (2 * sigma * sigma));
  }
}

class TopologicalPattern {
  final double width;
  final double height;
  final String seed;
  final List<Attractor> attractors = [];

  TopologicalPattern({
    required this.width,
    required this.height,
    required this.seed,
  }) {
    final random = Random(seed.hashCode);
    final numAttractors = 4 + random.nextInt(3); 
    for (int i = 0; i < numAttractors; i++) {
      attractors.add(Attractor(
        center: Offset(random.nextDouble() * width, random.nextDouble() * height),
        strength: 150.0 + random.nextDouble() * 250.0,
        sigma: 40.0 + random.nextDouble() * 100.0,
      ));
    }
  }

  Future<Image> createCachedImage(
    double canvasWidth, 
    double canvasHeight, {
    double density = 1.0, 
    double distortion = 1.0,
    required Color backgroundColor,
    required Color lineColor,
    required PatternType type,
    BossFigure bossFigure = BossFigure.none,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final random = Random(seed.hashCode);
    
    final noise = PerlinNoise(
      seed: seed.hashCode,
      frequency: 0.005 * (1.0 + distortion * 0.2),
    );

    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, canvasWidth, canvasHeight), bgPaint);

    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..isAntiAlias = true;

    final jitterMagnitude = 5.0 * distortion;

    // 1. DRAW REGULAR TOPOLOGY LINES
    if (type == PatternType.horizontal) {
      final step = 20.0 / density;
      for (double y = -canvasHeight * 0.5; y < canvasHeight * 1.5; y += step) {
        _drawPath(canvas, paint, noise, distortion, jitterMagnitude, random, canvasWidth, (x) => Offset(x, y));
      }
    } else if (type == PatternType.circular) {
      final step = 30.0 / density;
      final center = Offset(canvasWidth / 2, canvasHeight / 2);
      for (double r = 20.0; r < canvasWidth * 1.2; r += step) {
        _drawCircularPath(canvas, paint, noise, distortion, jitterMagnitude, random, center, r);
      }
    } else if (type == PatternType.grid) {
      final step = 40.0 / density;
      for (double y = -canvasHeight * 0.5; y < canvasHeight * 1.5; y += step) {
        _drawPath(canvas, paint, noise, distortion, jitterMagnitude, random, canvasWidth, (x) => Offset(x, y));
      }
      for (double x = -canvasWidth * 0.5; x < canvasWidth * 1.5; x += step) {
        _drawPath(canvas, paint, noise, distortion, jitterMagnitude, random, canvasHeight, (y) => Offset(x, y), isVertical: true);
      }
    } else if (type == PatternType.spiral) {
      final step = 10.0 / density;
      final center = Offset(canvasWidth / 2, canvasHeight / 2);
      _drawSpiralPath(canvas, paint, noise, distortion, jitterMagnitude, random, center, step);
    }

    // 2. DRAW BOSS FIGURE (Focal Point)
    if (bossFigure != BossFigure.none) {
      final bossPaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..isAntiAlias = true;
      
      final center = Offset(canvasWidth / 2, canvasHeight / 2);
      final radius = canvasWidth * 0.25;
      
      _drawBossFigure(canvas, bossPaint, noise, distortion, jitterMagnitude, random, center, radius, bossFigure);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(canvasWidth.toInt(), canvasHeight.toInt());
    picture.dispose();
    return image;
  }

  void _drawBossFigure(Canvas canvas, Paint paint, PerlinNoise noise, double distortion, double jitterMagnitude, Random random, Offset center, double radius, BossFigure figure) {
    int sides = 3;
    bool isCircle = false;
    
    switch (figure) {
      case BossFigure.triangle: sides = 3; break;
      case BossFigure.diamond: sides = 4; break;
      case BossFigure.pentagon: sides = 5; break;
      case BossFigure.hexagon: sides = 6; break;
      case BossFigure.circle: isCircle = true; break;
      default: return;
    }

    final path = Path();
    bool first = true;

    if (isCircle) {
      for (double angle = 0; angle < 2 * pi + 0.1; angle += 0.05) {
        final pos = _getDistortedPos(center.dx + cos(angle) * radius, center.dy + sin(angle) * radius, noise, distortion, jitterMagnitude, random);
        if (first) { path.moveTo(pos.dx, pos.dy); first = false; }
        else {
          path.lineTo(pos.dx, pos.dy);
        }
      }
    } else {
      // Draw polygon with many points per side to allow distortion
      for (int i = 0; i <= sides; i++) {
        final angle1 = (i * 2 * pi / sides) - pi / 2;
        final angle2 = ((i + 1) * 2 * pi / sides) - pi / 2;
        
        final p1 = Offset(center.dx + cos(angle1) * radius, center.dy + sin(angle1) * radius);
        final p2 = Offset(center.dx + cos(angle2) * radius, center.dy + sin(angle2) * radius);

        for (double t = 0; t < 1.0; t += 0.05) {
          final x = p1.dx + (p2.dx - p1.dx) * t;
          final y = p1.dy + (p2.dy - p1.dy) * t;
          final pos = _getDistortedPos(x, y, noise, distortion, jitterMagnitude, random);
          if (first) { path.moveTo(pos.dx, pos.dy); first = false; }
          else {
            path.lineTo(pos.dx, pos.dy);
          }
        }
      }
    }
    
    // Draw with glow
    canvas.drawPath(path, Paint()
      ..color = paint.color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    
    canvas.drawPath(path, paint);
  }

  Offset _getDistortedPos(double baseX, double baseY, PerlinNoise noise, double distortion, double jitterMagnitude, Random random) {
    double displacement = noise.getNoise2(baseX, baseY) * 40.0 * distortion;
    for (final attractor in attractors) {
      displacement += attractor.getValue(baseX, baseY) * distortion;
    }
    final jitter = (random.nextDouble() - 0.5) * jitterMagnitude;
    return Offset(baseX, baseY - (displacement + jitter));
  }

  void _drawPath(Canvas canvas, Paint paint, PerlinNoise noise, double distortion, double jitterMagnitude, Random random, double length, Offset Function(double) getBase, {bool isVertical = false}) {
    final path = Path();
    bool first = true;
    for (double i = -length * 0.5; i < length * 1.5; i += 10.0) {
      // Off-canvas samples only advance the jitter stream, so the visible line is unchanged.
      if (i < -10.0 || i > length + 10.0) {
        random.nextDouble();
        continue;
      }
      final base = getBase(i);
      final pos = _getDistortedPos(base.dx, base.dy, noise, distortion, jitterMagnitude, random);
      final finalPos = isVertical ? Offset(pos.dx - (pos.dy - base.dy), base.dy) : pos;

      if (first) { path.moveTo(finalPos.dx, finalPos.dy); first = false; }
      else {
        path.lineTo(finalPos.dx, finalPos.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawCircularPath(Canvas canvas, Paint paint, PerlinNoise noise, double distortion, double jitterMagnitude, Random random, Offset center, double radius) {
    final path = Path();
    bool first = true;
    for (double angle = 0; angle < 2 * pi + 0.1; angle += 0.1) {
      final baseX = center.dx + cos(angle) * radius;
      final baseY = center.dy + sin(angle) * radius;
      final pos = _getDistortedPos(baseX, baseY, noise, distortion, jitterMagnitude, random);
      // Adjust distortion to be radial for circles
      final dist = (pos.dy - baseY);
      final finalX = center.dx + cos(angle) * (radius + dist);
      final finalY = center.dy + sin(angle) * (radius + dist);

      if (first) { path.moveTo(finalX, finalY); first = false; }
      else {
        path.lineTo(finalX, finalY);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawSpiralPath(Canvas canvas, Paint paint, PerlinNoise noise, double distortion, double jitterMagnitude, Random random, Offset center, double step) {
    final path = Path();
    bool first = true;
    for (double angle = 0; angle < 30 * pi; angle += 0.1) {
      double r = angle * step;
      if (r > width * 1.2) break;
      final baseX = center.dx + cos(angle) * r;
      final baseY = center.dy + sin(angle) * r;
      final pos = _getDistortedPos(baseX, baseY, noise, distortion, jitterMagnitude, random);
      final dist = (pos.dy - baseY);
      final finalX = baseX + cos(angle) * dist;
      final finalY = baseY + sin(angle) * dist;

      if (first) { path.moveTo(finalX, finalY); first = false; }
      else {
        path.lineTo(finalX, finalY);
      }
    }
    canvas.drawPath(path, paint);
  }
}
