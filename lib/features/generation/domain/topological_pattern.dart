import 'dart:math';
import 'dart:ui';
import 'package:fast_noise/fast_noise.dart';

class TopologicalPattern {
  final double width;
  final double height;
  final String seed;

  TopologicalPattern({
    required this.width,
    required this.height,
    required this.seed,
  });

  List<Path> generateLines() {
    final random = Random(seed.hashCode);
    final noise = FastNoise(
      seed: seed.hashCode,
      noiseType: NoiseType.perlin,
      frequency: 0.01,
      octaves: 3,
    );

    final List<Path> paths = [];
    final step = 15.0; // Distance between base lines

    // We'll generate horizontal-ish lines that are distorted by noise
    for (double y = -height * 0.5; y < height * 1.5; y += step) {
      final path = Path();
      bool first = true;

      for (double x = -width * 0.5; x < width * 1.5; x += 5.0) {
        // Use noise to displace the Y position
        // Map noise (-1..1) to a displacement
        final n = noise.getNoise2(x, y);
        final displacement = n * 40.0;
        
        // Add a "hill" effect by influencing noise with distance from certain points
        // But for now, simple Perlin distortion
        
        if (first) {
          path.moveTo(x, y + displacement);
          first = false;
        } else {
          path.lineTo(x, y + displacement);
        }
      }
      paths.add(path);
    }

    return paths;
  }
}
