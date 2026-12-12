import 'dart:typed_data';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:squig/domain/models/level_spec.dart';
import 'package:squig/features/generation/domain/topological_pattern.dart';

class MovingBackground extends Component {
  final Vector2 puzzleSize;
  final LevelSpec levelSpec;
  late TopologicalPattern pattern;
  
  Image? _cachedImage;
  final Paint _paint = Paint();
  late final Rect _bounds = Rect.fromLTWH(0, 0, puzzleSize.x, puzzleSize.y);
  double _offsetX = 0;
  double _offsetY = 0;
  
  double _time = 0;
  static const double _speed = 20.0;

  MovingBackground({
    required this.puzzleSize, 
    required this.levelSpec,
  });

  @override
  Future<void> onLoad() async {
    pattern = TopologicalPattern(
      width: puzzleSize.x,
      height: puzzleSize.y,
      seed: levelSpec.seed,
    );
    
    _cachedImage = await pattern.createCachedImage(
      puzzleSize.x, 
      puzzleSize.y,
      density: levelSpec.lineDensity,
      distortion: levelSpec.distortion,
      backgroundColor: levelSpec.theme.backgroundColor,
      lineColor: levelSpec.theme.lineColor,
      type: levelSpec.patternType,
      bossFigure: levelSpec.bossFigure,
    );

    _applyShader();
  }

  @override
  void update(double dt) {
    _time += dt * _speed;
    // Quarter-unit steps: smooth drift, but no new shader on frames it wouldn't move.
    final x = (_time * 4).floor() / 4;
    final y = (_time * 2).floor() / 4;
    if (x == _offsetX && y == _offsetY) return;
    _offsetX = x;
    _offsetY = y;
    _applyShader();
  }

  void _applyShader() {
    final matrix = Matrix4.identity()
      ..setTranslationRaw(_offsetX, _offsetY, 0.0);
    _paint.shader = ImageShader(
      _cachedImage!,
      TileMode.mirror,
      TileMode.mirror,
      Float64List.fromList(matrix.storage),
    );
  }

  @override
  void render(Canvas canvas) {
    if (_cachedImage == null) return;
    canvas.drawRect(_bounds, _paint);
  }
}
