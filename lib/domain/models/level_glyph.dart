import 'dart:math';
import 'dart:ui';

/// Level names, each paired with an abstract line glyph that hints at the name.
enum LevelGlyph {
  originPoint('Origin Point'),
  refraction('Refraction'),
  liquidGates('Liquid Gates'),
  oscillation('Oscillation'),
  flux('Flux'),
  resonance('Resonance'),
  voidGlyph('Void'),
  gravity('Gravity'),
  singularity('Singularity'),
  horizon('Horizon'),
  event('Event'),
  entropy('Entropy'),
  equilibrium('Equilibrium'),
  duality('Duality'),
  zenith('Zenith');

  const LevelGlyph(this.title);
  final String title;

  static LevelGlyph forLevel(int number) => values[(number - 1) % values.length];

  /// Stroke path inside a [s] x [s] box.
  Path path(double s) {
    final c = s / 2;
    Offset p(double x, double y) => Offset(x * s, y * s);
    Rect circle(double x, double y, double r) =>
        Rect.fromCircle(center: p(x, y), radius: r * s);
    final path = Path();

    switch (this) {
      case LevelGlyph.originPoint:
        path
          ..addOval(circle(.5, .5, .04))
          ..addOval(circle(.5, .5, .22))
          ..addOval(circle(.5, .5, .42));
      case LevelGlyph.refraction:
        path
          ..addPolygon([p(.5, .15), p(.82, .8), p(.18, .8)], true)
          ..addPolygon([p(.02, .6), p(.33, .5)], false);
        for (final y in [.35, .5, .65]) {
          path.addPolygon([p(.67, .5), p(.98, y)], false);
        }
      case LevelGlyph.liquidGates:
        path
          ..moveTo(.2 * s, .88 * s)
          ..lineTo(.2 * s, .42 * s)
          ..arcToPoint(p(.8, .42), radius: Radius.circular(.3 * s))
          ..lineTo(.8 * s, .88 * s);
        _wave(path, s, .2, .8, .62, .04, 1.5);
        _wave(path, s, .2, .8, .76, .04, 1.5);
      case LevelGlyph.oscillation:
        _wave(path, s, .05, .95, .5, .3, 2);
      case LevelGlyph.flux:
        for (final y in [.3, .5, .7]) {
          _wave(path, s, .05, .95, y, .08, 1.25);
        }
      case LevelGlyph.resonance:
        path.addOval(circle(.5, .5, .04));
        for (final r in [.18, .3, .42]) {
          path
            ..addArc(circle(.5, .5, r), -pi / 4, pi / 2)
            ..addArc(circle(.5, .5, r), 3 * pi / 4, pi / 2);
        }
      case LevelGlyph.voidGlyph:
        for (var i = 0; i < 16; i++) {
          final a = i * pi / 8;
          path.addOval(Rect.fromCircle(
              center: Offset(c + .42 * s * cos(a), c + .42 * s * sin(a)),
              radius: .015 * s));
        }
      case LevelGlyph.gravity:
        path
          ..addOval(circle(.5, .6, .14))
          ..addPolygon([p(.1, .88), p(.9, .88)], false)
          ..addPolygon([p(.38, .12), p(.38, .36)], false)
          ..addPolygon([p(.5, .06), p(.5, .34)], false)
          ..addPolygon([p(.62, .12), p(.62, .36)], false);
      case LevelGlyph.singularity:
        const turns = 3, steps = 120;
        for (var i = 0; i <= steps; i++) {
          final t = i / steps;
          final a = t * turns * 2 * pi;
          final r = .45 * s * (1 - t);
          final o = Offset(c + r * cos(a), c + r * sin(a));
          i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
        }
      case LevelGlyph.horizon:
        path
          ..addArc(circle(.5, .62, .26), pi, pi)
          ..addPolygon([p(.04, .62), p(.96, .62)], false)
          ..addPolygon([p(.2, .76), p(.8, .76)], false)
          ..addPolygon([p(.35, .9), p(.65, .9)], false);
      case LevelGlyph.event:
        path.addOval(circle(.5, .5, .05));
        for (var i = 0; i < 8; i++) {
          final a = i * pi / 4;
          final outer = i.isEven ? .45 : .3;
          path.addPolygon([
            Offset(c + .14 * s * cos(a), c + .14 * s * sin(a)),
            Offset(c + outer * s * cos(a), c + outer * s * sin(a)),
          ], false);
        }
      case LevelGlyph.entropy:
        final rng = Random(7);
        for (var i = 0; i < 16; i++) {
          final jitter = .02 + .1 * (i / 15);
          final x = .2 + (i % 4) * .2 + (rng.nextDouble() - .5) * jitter;
          final y = .2 + (i ~/ 4) * .2 + (rng.nextDouble() - .5) * jitter;
          path.addRect(Rect.fromCenter(center: p(x, y), width: .06 * s, height: .06 * s));
        }
      case LevelGlyph.equilibrium:
        path
          ..addPolygon([p(.5, .56), p(.38, .86), p(.62, .86)], true)
          ..addPolygon([p(.08, .56), p(.92, .56)], false)
          ..addOval(circle(.2, .43, .1))
          ..addOval(circle(.8, .43, .1));
      case LevelGlyph.duality:
        path
          ..addOval(circle(.37, .5, .3))
          ..addOval(circle(.63, .5, .3));
      case LevelGlyph.zenith:
        path
          ..addPolygon([p(.12, .84), p(.5, .32), p(.88, .84)], false)
          ..addOval(circle(.5, .12, .05));
    }
    return path;
  }

  static void _wave(Path path, double s, double x0, double x1, double y,
      double amp, double cycles) {
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = (x0 + (x1 - x0) * t) * s;
      final yy = (y + amp * sin(t * cycles * 2 * pi)) * s;
      i == 0 ? path.moveTo(x, yy) : path.lineTo(x, yy);
    }
  }
}
