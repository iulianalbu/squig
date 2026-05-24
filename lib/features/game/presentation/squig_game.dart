import 'dart:math';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/moving_background.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  
  bool isComplete = false;
  late Vector2 puzzleSize;
  late Vector2 pieceSize;
  late Vector2 puzzleTopLeft;
  late MovingBackground background;
  
  final List<Vector2> slotPositions = [];

  SquigGame({required this.puzzleId});

  @override
  Future<void> onLoad() async {
    final minSide = min(size.x, size.y);
    puzzleSize = Vector2(minSide * 0.9, minSide * 0.9);
    pieceSize = puzzleSize / 3;

    background = MovingBackground(puzzleSize: puzzleSize);
    await background.onLoad();

    final center = size / 2;
    puzzleTopLeft = center - puzzleSize / 2;

    for (int i = 0; i < 9; i++) {
      final row = i ~/ 3;
      final col = i % 3;
      final pos = puzzleTopLeft + Vector2(col * pieceSize.x + pieceSize.x / 2, row * pieceSize.y + pieceSize.y / 2);
      slotPositions.add(pos);
    }

    final List<int> shuffledSlots = List.generate(9, (index) => index)..shuffle(Random(puzzleId.hashCode));

    for (int homeIndex = 0; homeIndex < 9; homeIndex++) {
      final currentSlot = shuffledSlots[homeIndex];
      
      add(PieceComponent(
        homeIndex: homeIndex,
        currentSlot: currentSlot,
        position: slotPositions[currentSlot].clone(),
        size: pieceSize,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isComplete) {
      background.update(dt);
    }
  }

  void onPieceSlide(PieceComponent piece, SlideDirection direction) {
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
      return; // Out of bounds
    }

    final targetSlot = targetRow * 3 + targetCol;
    final otherPiece = children.query<PieceComponent>().firstWhere((p) => p.currentSlot == targetSlot);
    
    final oldSlot = piece.currentSlot;
    final oldPosition = slotPositions[oldSlot].clone();
    final targetPosition = slotPositions[targetSlot].clone();

    piece.slideTo(targetPosition, targetSlot);
    otherPiece.slideTo(oldPosition, oldSlot);

    _checkCompletion();
  }

  void _checkCompletion() {
    final pieces = children.query<PieceComponent>();
    if (pieces.every((p) => p.currentSlot == p.homeIndex)) {
      _onPuzzleComplete();
    }
  }

  void _onPuzzleComplete() {
    if (isComplete) return;
    isComplete = true;
    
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
