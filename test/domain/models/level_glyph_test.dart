import 'package:flutter_test/flutter_test.dart';
import 'package:squig/domain/models/level_glyph.dart';

void main() {
  test('Levels cycle through the 15 names', () {
    expect(LevelGlyph.forLevel(1).title, 'Origin Point');
    expect(LevelGlyph.forLevel(15).title, 'Zenith');
    expect(LevelGlyph.forLevel(16), LevelGlyph.originPoint);
  });

  test('Every glyph draws something inside its box', () {
    const s = 200.0;
    for (final g in LevelGlyph.values) {
      // Sample the drawn curve: getBounds() includes arc control points.
      final metrics = g.path(s).computeMetrics().toList();
      expect(metrics, isNotEmpty, reason: g.name);
      for (final m in metrics) {
        for (var d = 0.0; d <= m.length; d += 2) {
          final o = m.getTangentForOffset(d)!.position;
          expect(o.dx >= -0.5 && o.dy >= -0.5 && o.dx <= s + 0.5 && o.dy <= s + 0.5,
              isTrue, reason: '${g.name} point $o');
        }
      }
    }
  });
}
