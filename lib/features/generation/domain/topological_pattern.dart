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
        center: Offset(random.nextDouble() * width * 2, random.nextDouble() * height * 2),
        strength: 150.0 + random.nextDouble() * 250.0,
        sigma: 40.0 + random.nextDouble() * 80.0,
      ));
    }
  }

  Future<Image> createCachedImage(double canvasWidth, double canvasHeight, {double density = 1.0, double distortion = 1.0}) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    
    final noise = PerlinNoise(
      seed: seed.hashCode,
      frequency: 0.005 * distortion,
    );

    final bgPaint = Paint()..color = const Color(0xFF121212);
    canvas.drawRect(Rect.fromLTWH(0, 0, canvasWidth, canvasHeight), bgPaint);

    final paint = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    final step = 8.0 / density;
    for (double y = -canvasHeight * 0.2; y < canvasHeight * 1.2; y += step) {
      final path = Path();
      bool first = true;
      for (double x = -canvasWidth * 0.2; x < canvasWidth * 1.2; x += 5.0) {
        double displacement = noise.getNoise2(x, y) * 25.0 * distortion;
        for (final attractor in attractors) {
          displacement += attractor.getValue(x, y) * distortion;
        }
        if (first) {
          path.moveTo(x, y - displacement);
          first = false;
        } else {
          path.lineTo(x, y - displacement);
        }
      }
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    return await picture.toImage(canvasWidth.toInt(), canvasHeight.toInt());
  }
}
