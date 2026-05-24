import 'dart:math';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:provider/provider.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/moving_background.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  
  bool isComplete = false;
  final Vector2 puzzleSize = Vector2.all(900.0);
  late Vector2 pieceSize;
  late MovingBackground background;
  
  final List<Vector2> slotPositions = [];
  final World puzzleWorld = World();

  SquigGame({required this.puzzleId});

  @override
  Color backgroundColor() => const Color(0xFF121212);

  @override
  Future<void> onLoad() async {
    pieceSize = puzzleSize / 3;

    // 1. Initialize Background (Logical size 900x900)
    background = MovingBackground(puzzleSize: puzzleSize, seed: puzzleId);
    await background.onLoad();

    // 2. Setup World & Camera
    // We add our own world and point the built-in camera to it.
    add(puzzleWorld);
    camera.world = puzzleWorld;
    
    // Configure viewfinder to always center at 0,0 in the world
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.anchor = Anchor.center;

    // 3. Setup Slot Positions (relative to world center 0,0)
    final topLeft = -puzzleSize / 2;
    for (int i = 0; i < 9; i++) {
      final row = i ~/ 3;
      final col = i % 3;
      final pos = topLeft + Vector2(
        col * pieceSize.x + pieceSize.x / 2,
        row * pieceSize.y + pieceSize.y / 2,
      );
      slotPositions.add(pos);
    }

    // 4. Shuffle and Add Pieces
    final List<int> shuffledSlots = List.generate(9, (index) => index)..shuffle(Random(puzzleId.hashCode));

    for (int homeIndex = 0; homeIndex < 9; homeIndex++) {
      final currentSlot = shuffledSlots[homeIndex];
      
      puzzleWorld.add(PieceComponent(
        homeIndex: homeIndex,
        currentSlot: currentSlot,
        position: slotPositions[currentSlot].clone(),
        size: pieceSize,
      ));
    }

    _updateLayout();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _updateLayout();
  }

  void _updateLayout() {
    if (!isLoaded) return;
    
    // Fit 900x900 into the screen.
    // Zoom = Screen pixels / logical world units
    final minSide = min(size.x, size.y);
    camera.viewfinder.zoom = minSide / puzzleSize.x;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isComplete) {
      final appState = buildContext?.read<AppState>();
      final speedMultiplier = appState?.backgroundSpeed ?? 1.0;
      background.update(dt * speedMultiplier);
    }
  }

  void onPieceSlide(PieceComponent piece, SlideDirection direction) {
    if (puzzleWorld.children.query<PieceComponent>().any((p) => p.isAnimating)) return;

    final currentRow = piece.currentSlot ~/ 3;
    final currentCol = piece.currentSlot % 3;
    
    int targetRow = currentRow;
    int targetCol = currentCol;

    switch (direction) {
      case SlideDirection.up: targetRow--; break;
      case SlideDirection.down: targetRow++; break;
      case SlideDirection.left: targetCol--; break;
      case SlideDirection.right: targetCol++; break;
    }

    if (targetRow < 0 || targetRow >= 3 || targetCol < 0 || targetCol >= 3) {
      return; 
    }

    final targetSlot = targetRow * 3 + targetCol;
    final otherPiece = puzzleWorld.children.query<PieceComponent>().firstWhere((p) => p.currentSlot == targetSlot);
    
    final oldSlot = piece.currentSlot;
    final oldPosition = slotPositions[oldSlot].clone();
    final targetPosition = slotPositions[targetSlot].clone();

    piece.slideTo(targetPosition, targetSlot);
    otherPiece.slideTo(oldPosition, oldSlot);

    _checkCompletion();
  }

  void _checkCompletion() {
    final pieces = puzzleWorld.children.query<PieceComponent>();
    if (pieces.every((p) => p.currentSlot == p.homeIndex)) {
      _onPuzzleComplete();
    }
  }

  void _onPuzzleComplete() {
    if (isComplete) return;
    isComplete = true;

    final appState = buildContext?.read<AppState>();
    if (appState != null) {
      appState.completeLevel(puzzleId);
    }
    
    // Success UI
    add(TextComponent(
      text: 'SOLVED!',
      position: size / 2,
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF00FFCC),
          fontSize: 64,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(color: Color(0xFF000000), offset: Offset(2, 2), blurRadius: 4),
          ],
        ),
      ),
    )..priority = 200);
  }
}
