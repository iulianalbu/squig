import 'dart:ui';
import 'package:flame/components.dart';
import 'package:squig/features/generation/domain/topological_pattern.dart';

class MovingBackground extends Component {
  final Vector2 puzzleSize;
  final String seed;
  late TopologicalPattern pattern;
  
  Image? _cachedImage;
  Offset offset = Offset.zero;
  final Offset velocity = const Offset(15, 10);

  MovingBackground({required this.puzzleSize, required this.seed});

  @override
  Future<void> onLoad() async {
    pattern = TopologicalPattern(
      width: puzzleSize.x,
      height: puzzleSize.y,
      seed: seed,
    );
    
    // Cache a larger area to allow seamless panning
    _cachedImage = await pattern.createCachedImage(puzzleSize.x * 2, puzzleSize.y * 2);
  }

  @override
  void update(double dt) {
    offset += velocity * dt;
    
    // Wrap offset based on the cached image size
    if (offset.dx > puzzleSize.x) offset = Offset(offset.dx - puzzleSize.x, offset.dy);
    if (offset.dy > puzzleSize.y) offset = Offset(offset.dx, offset.dy - puzzleSize.y);
  }

  @override
  void render(Canvas canvas) {
    if (_cachedImage == null) return;

    // Draw the sub-rectangle of the cached image
    canvas.drawImageRect(
      _cachedImage!,
      Rect.fromLTWH(offset.dx, offset.dy, puzzleSize.x, puzzleSize.y),
      Rect.fromLTWH(0, 0, puzzleSize.x, puzzleSize.y),
      Paint(),
    );
  }
}
