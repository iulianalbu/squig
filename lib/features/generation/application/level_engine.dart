import 'dart:math';
import 'dart:ui';
import 'package:squig/domain/models/level_spec.dart';

class LevelEngine {
  static const Color neonCyan = Color(0xFF00DDDD);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color deepCharcoal = Color(0xFF1A1A1A);
  static const Color voidBlack = Color(0xFF000000);

  static final List<SquigTheme> _themes = [
    const SquigTheme(backgroundColor: voidBlack, lineColor: neonCyan), 
    const SquigTheme(backgroundColor: voidBlack, lineColor: Color(0xFF00FFCC)), 
    const SquigTheme(backgroundColor: voidBlack, lineColor: Color(0xFFFF00FF)), 
    const SquigTheme(backgroundColor: voidBlack, lineColor: Color(0xFF64FFDA)), 
    const SquigTheme(backgroundColor: voidBlack, lineColor: silver),
  ];

  /// True if every unlocked tile can reach every other by swapping with
  /// 4-neighbours (pieces only ever swap with adjacent unlocked pieces).
  static bool _freeTilesConnected(int rows, int cols, Set<int> locked) {
    final total = rows * cols;
    final start = Iterable<int>.generate(total).firstWhere(
      (i) => !locked.contains(i),
      orElse: () => -1,
    );
    if (start < 0) return true;
    final seen = {start};
    final stack = [start];
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      final r = i ~/ cols, c = i % cols;
      for (final n in [
        if (r > 0) i - cols,
        if (r < rows - 1) i + cols,
        if (c > 0) i - 1,
        if (c < cols - 1) i + 1,
      ]) {
        if (!locked.contains(n) && seen.add(n)) stack.add(n);
      }
    }
    return seen.length == total - locked.length;
  }

  static LevelSpec generate(int levelNumber) {
    final seed = 'squig_level_$levelNumber';
    final random = Random(levelNumber);

    // 1. AGGRESSIVE GRID SCALING
    int rows = 3;
    int cols = 3;
    if (levelNumber >= 10) {
      rows = 4;
      cols = 4;
    }
    if (levelNumber >= 20) {
      rows = 5;
      cols = 5;
    }
    
    // 2. TIGHTER MOVE LIMITS (Challenge Par)
    // Level 1: 30 moves, Level 10: 25 moves (on 4x4!), Level 20: 35 moves (on 5x5)
    int baseMoves = (rows * cols) * 3; // roughly 3 moves per tile
    int difficultyPenalty = (levelNumber ~/ 2);
    int maxMoves = max(15, baseMoves + 10 - difficultyPenalty);

    // 3. HIGHER DISTORTION & COMPLEXITY
    double distortion;
    double lineDensity;
    
    if (levelNumber == 1) {
      distortion = 1.0; // Started at 0.6 before
      lineDensity = 0.5;
    } else {
      // Scale distortion faster
      distortion = 1.2 + (levelNumber * 0.15); 
      lineDensity = 0.4 + (levelNumber * 0.03);
    }

    EdgeStyle edgeStyle = EdgeStyle.straight;
    
    final themeIndex = ((levelNumber - 1) ~/ 5) % _themes.length;
    final theme = _themes[themeIndex];

    final patternIndex = ((levelNumber - 1) ~/ 5) % PatternType.values.length;
    final patternType = PatternType.values[patternIndex];

    // 4. MORE LOCKED PIECES
    final List<int> lockedIndices = [];
    if (levelNumber >= 8) {
      int numToLock = (levelNumber ~/ 6).clamp(0, 5);
      final totalPieces = rows * cols;
      while (lockedIndices.length < numToLock) {
        int idx = random.nextInt(totalPieces);
        // A lock that walls off free tiles makes the shuffle unsolvable.
        if (!lockedIndices.contains(idx) &&
            _freeTilesConnected(rows, cols, {...lockedIndices, idx})) {
          lockedIndices.add(idx);
        }
      }
    }

    BossFigure bossFigure = BossFigure.none;
    if (levelNumber % 5 == 0) {
      final figures = [
        BossFigure.triangle, 
        BossFigure.diamond, 
        BossFigure.pentagon, 
        BossFigure.hexagon, 
        BossFigure.circle
      ];
      bossFigure = figures[((levelNumber ~/ 5) - 1) % figures.length];
    }

    return LevelSpec(
      levelNumber: levelNumber,
      rows: rows,
      cols: cols,
      maxMoves: maxMoves,
      distortion: distortion,
      lineDensity: lineDensity,
      edgeStyle: edgeStyle,
      patternType: patternType,
      lockedIndices: lockedIndices,
      bossFigure: bossFigure,
      theme: theme,
      seed: seed,
    );
  }
}
