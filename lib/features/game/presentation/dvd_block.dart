import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:squig/domain/models/level_glyph.dart';

/// Foreground level glyph that bounces like a DVD screensaver inside [bounds].
/// Lives in puzzle space, so each piece draws its own window of it.
class DvdBlock {
  static const double _speed = 140;

  final Vector2 bounds;
  final Vector2 size = Vector2.all(200);
  late final Vector2 position;
  late final Vector2 velocity;

  final Path _glyph;
  final Paint _stroke;
  final Paint _glow;
  /// Blurred glow baked once; a live blur mask per piece per frame is costly.
  Image? _glowImage;
  late final Rect _glowRect = _glyph.getBounds().inflate(56); // stroke 9 + ~3 sigma
  final Paint _imagePaint = Paint()..filterQuality = FilterQuality.low;

  DvdBlock({
    required this.bounds,
    required Color color,
    required LevelGlyph glyph,
    required int seed,
  })  : _glyph = glyph.path(200),
        _stroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
        _glow = Paint()
          ..color = color.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14) {
    final rng = Random(seed);
    position = Vector2(
      rng.nextDouble() * (bounds.x - size.x),
      rng.nextDouble() * (bounds.y - size.y),
    );
    velocity = Vector2(
      rng.nextBool() ? _speed : -_speed,
      rng.nextBool() ? _speed * 0.75 : -_speed * 0.75,
    );
  }

  void update(double dt) {
    position.addScaled(velocity, dt);
    final maxX = bounds.x - size.x;
    final maxY = bounds.y - size.y;
    if (position.x <= 0 || position.x >= maxX) {
      velocity.x = position.x <= 0 ? velocity.x.abs() : -velocity.x.abs();
      position.x = position.x.clamp(0, maxX);
    }
    if (position.y <= 0 || position.y >= maxY) {
      velocity.y = position.y <= 0 ? velocity.y.abs() : -velocity.y.abs();
      position.y = position.y.clamp(0, maxY);
    }
  }

  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(position.x, position.y);
    canvas.drawImage(_glowImage ??= _bakeGlow(), _glowRect.topLeft, _imagePaint);
    canvas.drawPath(_glyph, _stroke);
    canvas.restore();
  }

  Image _bakeGlow() {
    final recorder = PictureRecorder();
    Canvas(recorder)
      ..translate(-_glowRect.left, -_glowRect.top)
      ..drawPath(_glyph, _glow);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_glowRect.width.ceil(), _glowRect.height.ceil());
    picture.dispose();
    return image;
  }

  void dispose() {
    _glowImage?.dispose();
    _glowImage = null;
  }
}
