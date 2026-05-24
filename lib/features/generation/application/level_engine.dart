import 'dart:math';
import 'package:squig/domain/models/level_spec.dart';

class LevelEngine {
  static LevelSpec generate(int levelNumber) {
    final seed = 'squig_level_$levelNumber';

    int rows = 3;
    int cols = 3;
    if (levelNumber > 20) {
      rows = 4;
      cols = 4;
    }
    
    int maxMoves = max(20, 50 - (levelNumber - 1) * 2);

    // Level 1 refinement: make it slightly more readable but still distorted
    double distortion;
    double lineDensity;
    
    if (levelNumber == 1) {
      distortion = 0.6; // Slightly less than 0.8 to help readability
      lineDensity = 0.6; // Higher density for Level 1 to provide more "visual anchor" lines
    } else {
      distortion = 0.8 + (levelNumber * 0.1);
      lineDensity = 0.4 + (levelNumber * 0.015);
    }

    EdgeStyle edgeStyle = EdgeStyle.straight;

    return LevelSpec(
      levelNumber: levelNumber,
      rows: rows,
      cols: cols,
      maxMoves: maxMoves,
      distortion: distortion,
      lineDensity: lineDensity,
      edgeStyle: edgeStyle,
      seed: seed,
    );
  }
}
