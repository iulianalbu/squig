import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:squig/domain/models/level_spec.dart';
import 'package:squig/features/generation/domain/topological_pattern.dart';

class MovingBackground extends Component {
  final Vector2 puzzleSize;
  final LevelSpec levelSpec;
  late TopologicalPattern pattern;
  
  Image? _cachedImage;
  ImageShader? _shader;
  bool _disposed = false;
  final Paint _paint = Paint();
  late final Rect _bounds = Rect.fromLTWH(0, 0, puzzleSize.x, puzzleSize.y);
  
  double _time = 0;
  static const double _speed = 20.0;

  MovingBackground({
    required this.puzzleSize, 
    required this.levelSpec,
  });

  @visibleForTesting
  Image? get cachedImage => _cachedImage;

  @override
  Future<void> onLoad() async {
    pattern = TopologicalPattern(
      width: puzzleSize.x,
      height: puzzleSize.y,
      seed: levelSpec.seed,
    );
    
    final image = await pattern.createCachedImage(
      puzzleSize.x, 
      puzzleSize.y,
      density: levelSpec.lineDensity,
      distortion: levelSpec.distortion,
      backgroundColor: levelSpec.theme.backgroundColor,
      lineColor: levelSpec.theme.lineColor,
      type: levelSpec.patternType,
      bossFigure: levelSpec.bossFigure,
    );
    // The game can be removed while the image is still rasterising.
    if (_disposed) {
      image.dispose();
      return;
    }
    _cachedImage = image;
    _paint.shader = _shader = ImageShader(image, TileMode.mirror, TileMode.mirror, Float64List.fromList(Matrix4.identity().storage));
  }

  @override
  void update(double dt) {
    if (_cachedImage == null) return;
    _time += dt * _speed;
  }

  @override
  void render(Canvas canvas) {
    if (_cachedImage == null) return;
    // Drift by moving the canvas, not by rebuilding the shader every frame.
    final dx = _time;
    final dy = _time / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.drawRect(_bounds.shift(Offset(-dx, -dy)), _paint);
    canvas.restore();
  }

  /// Frees the shader and the full-size pattern image; safe before [onLoad] finished.
  void dispose() {
    _disposed = true;
    _paint.shader = null;
    _shader?.dispose();
    _shader = null;
    _cachedImage?.dispose();
    _cachedImage = null;
  }
}
