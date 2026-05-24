import 'dart:math';
import 'dart:ui';
import 'package:fast_noise/fast_noise.dart';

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
      ..color = lineColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..isAntiAlias = true;

    final step = 20.0 / density;
    for (double y = -canvasHeight * 0.5; y < canvasHeight * 1.5; y += step) {
      final path = Path();
      bool first = true;
      final jitterMagnitude = 5.0 * distortion;

      for (double x = -canvasWidth * 0.5; x < canvasWidth * 1.5; x += 10.0) {
        double displacement = noise.getNoise2(x, y) * 40.0 * distortion;
        for (final attractor in attractors) {
          displacement += attractor.getValue(x, y) * distortion;
        }

        final jitter = (random.nextDouble() - 0.5) * jitterMagnitude;
        final finalY = y - displacement + jitter;

        if (first) {
          path.moveTo(x, finalY);
          first = false;
        } else {
          path.lineTo(x, finalY);
        }
      }
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    return await picture.toImage(canvasWidth.toInt(), canvasHeight.toInt());
  }
}
