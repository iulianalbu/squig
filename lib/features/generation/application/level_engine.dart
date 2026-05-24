import 'dart:math';
import 'dart:ui';
import 'package:squig/domain/models/level_spec.dart';

class LevelEngine {
  static final List<SquigTheme> _themes = [
    const SquigTheme(backgroundColor: Color(0xFF121212), lineColor: Color(0xFFE0E0E0)), // Classic
    const SquigTheme(backgroundColor: Color(0xFF0A192F), lineColor: Color(0xFF64FFDA)), // Cyber
    const SquigTheme(backgroundColor: Color(0xFF1A1A2E), lineColor: Color(0xFFE94560)), // Neon
    const SquigTheme(backgroundColor: Color(0xFF0D1B2A), lineColor: Color(0xFF415A77)), // Deep Sea
    const SquigTheme(backgroundColor: Color(0xFF1B4332), lineColor: Color(0xFF95D5B2)), // Jungle
    const SquigTheme(backgroundColor: Color(0xFF432818), lineColor: Color(0xFFBB9457)), // Desert
  ];

  static LevelSpec generate(int levelNumber) {
    final seed = 'squig_level_$levelNumber';

    int rows = 3;
    int cols = 3;
    if (levelNumber > 20) {
      rows = 4;
      cols = 4;
    }
    
    int maxMoves = max(20, 50 - (levelNumber - 1) * 2);

    double distortion;
    double lineDensity;
    
    if (levelNumber == 1) {
      distortion = 0.6;
      lineDensity = 0.6;
    } else {
      distortion = 0.8 + (levelNumber * 0.1);
      lineDensity = 0.4 + (levelNumber * 0.015);
    }

    EdgeStyle edgeStyle = EdgeStyle.straight;
    
    // Rotate theme every 5 levels
    final themeIndex = ((levelNumber - 1) ~/ 5) % _themes.length;
    final theme = _themes[themeIndex];

    return LevelSpec(
      levelNumber: levelNumber,
      rows: rows,
      cols: cols,
      maxMoves: maxMoves,
      distortion: distortion,
      lineDensity: lineDensity,
      edgeStyle: edgeStyle,
      theme: theme,
      seed: seed,
    );
  }
}
