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
  ImageShader? _shader;
  
  double _time = 0;
  static const double _speed = 20.0; // Slow constant speed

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
    
    // Generate a smaller tileable pattern
    _cachedImage = await pattern.createCachedImage(
      puzzleSize.x, 
      puzzleSize.y,
      density: levelSpec.lineDensity,
      distortion: levelSpec.distortion,
    );

    _shader = ImageShader(
      _cachedImage!,
      TileMode.mirror, // This ensures seamless looping
      TileMode.mirror,
      Float64List.fromList(Matrix4.identity().storage),
    );
  }

  @override
  void update(double dt) {
    _time += dt * _speed;
    
    // Update shader matrix for movement
    final matrix = Matrix4.identity();
    matrix.setTranslationRaw(_time, _time * 0.5, 0.0);
    
    _shader = ImageShader(
      _cachedImage!,
      TileMode.mirror,
      TileMode.mirror,
      Float64List.fromList(matrix.storage),
    );
  }

  @override
  void render(Canvas canvas) {
    if (_shader == null) return;

    final paint = Paint()..shader = _shader;
    // Draw over the entire puzzle area
    canvas.drawRect(Rect.fromLTWH(0, 0, puzzleSize.x, puzzleSize.y), paint);
  }
}
