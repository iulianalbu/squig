import 'package:flutter_test/flutter_test.dart';
import 'package:squig/features/generation/application/level_engine.dart';

/// Free (unlocked) tiles reachable from the first free tile by 4-neighbour swaps.
int _reachableFree(int rows, int cols, Set<int> locked) {
  final start = List.generate(rows * cols, (i) => i).firstWhere((i) => !locked.contains(i));
  final seen = {start};
  final stack = [start];
  while (stack.isNotEmpty) {
    final i = stack.removeLast();
    final r = i ~/ cols, c = i % cols;
    for (final (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
      final nr = r + dr, nc = c + dc;
      final n = nr * cols + nc;
      if (nr < 0 || nr >= rows || nc < 0 || nc >= cols) continue;
      if (locked.contains(n) || !seen.add(n)) continue;
      stack.add(n);
    }
  }
  return seen.length;
}

void main() {
  test('locked tiles never wall off free tiles (every level solvable)', () {
    for (var level = 1; level <= 500; level++) {
      final spec = LevelEngine.generate(level);
      final locked = spec.lockedIndices.toSet();
      final free = spec.rows * spec.cols - locked.length;
      expect(_reachableFree(spec.rows, spec.cols, locked), free,
          reason: 'level $level locked=${spec.lockedIndices}');
    }
  });

  test('generation is deterministic per level', () {
    expect(LevelEngine.generate(42).lockedIndices, LevelEngine.generate(42).lockedIndices);
  });
}
