import 'dart:ui';
import 'package:flame/components.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/generation/domain/topological_pattern.dart';

class MovingBackground extends Component {
  final Vector2 puzzleSize;
  final String seed;
  final AppState appState;
  late TopologicalPattern pattern;
  
  Image? _cachedImage;
  Offset offset = Offset.zero;
  final Offset velocity = const Offset(15, 10);

  MovingBackground({
    required this.puzzleSize, 
    required this.seed,
    required this.appState,
  });

  @override
  Future<void> onLoad() async {
    pattern = TopologicalPattern(
      width: puzzleSize.x,
      height: puzzleSize.y,
      seed: seed,
    );
    
    // Use the explicitly passed appState to avoid late game-reference lookups
    _cachedImage = await pattern.createCachedImage(
      puzzleSize.x * 2, 
      puzzleSize.y * 2,
      density: appState.lineDensity,
      distortion: appState.distortion,
    );
  }

  @override
  void update(double dt) {
    // Also use the passed appState for the speed multiplier
    offset += velocity * (dt * appState.backgroundSpeed);
    
    if (offset.dx > puzzleSize.x) offset = Offset(offset.dx - puzzleSize.x, offset.dy);
    if (offset.dy > puzzleSize.y) offset = Offset(offset.dx, offset.dy - puzzleSize.y);
  }

  @override
  void render(Canvas canvas) {
    if (_cachedImage == null) return;

    canvas.drawImageRect(
      _cachedImage!,
      Rect.fromLTWH(offset.dx, offset.dy, puzzleSize.x, puzzleSize.y),
      Rect.fromLTWH(0, 0, puzzleSize.x, puzzleSize.y),
      Paint(),
    );
  }
}
