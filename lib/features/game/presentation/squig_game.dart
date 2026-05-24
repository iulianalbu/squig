import 'dart:math';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' show Curves, TextStyle, Shadow, Colors;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/domain/models/level_spec.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/moving_background.dart';
import 'package:squig/features/generation/application/level_engine.dart';
import 'package:squig/features/generation/domain/squiggle_grid.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  late final int levelNumber;
  late final LevelSpec levelSpec;
  
  static const double logicalSize = 900.0;
  static const double hudSpace = 150.0;
  
  bool isComplete = false;
  bool isFailed = false;
  int movesUsed = 0;
  
  // Hint system
  bool showHints = false;
  int hintsRemaining = 3;

  final Vector2 puzzleSize = Vector2.all(logicalSize);
  late Vector2 pieceSize;
  late MovingBackground background;
  late SquiggleGrid grid;
  
  final List<Vector2> slotPositions = [];
  final World puzzleWorld = World();
  late TextComponent movesText;

  SquigGame({required this.puzzleId}) {
    levelNumber = int.tryParse(puzzleId) ?? 1;
    levelSpec = LevelEngine.generate(levelNumber);
  }

  @override
  Color backgroundColor() => const Color(0xFF121212);

  @override
  Future<void> onLoad() async {
    camera = CameraComponent.withFixedResolution(
      width: logicalSize,
      height: logicalSize + hudSpace,
      world: puzzleWorld,
    );
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.anchor = Anchor.topLeft;
    add(camera);
    add(puzzleWorld);

    pieceSize = Vector2(puzzleSize.x / levelSpec.cols, puzzleSize.y / levelSpec.rows);

    background = MovingBackground(
      puzzleSize: puzzleSize, 
      levelSpec: levelSpec,
    );
    await background.onLoad();

    grid = SquiggleGrid(
      rows: levelSpec.rows,
      cols: levelSpec.cols,
      width: puzzleSize.x,
      height: puzzleSize.y,
      seed: levelSpec.seed,
      style: levelSpec.edgeStyle,
    );

    final totalPieces = levelSpec.rows * levelSpec.cols;
    for (int i = 0; i < totalPieces; i++) {
      final row = i ~/ levelSpec.cols;
      final col = i % levelSpec.cols;
      final pos = Vector2(
        col * pieceSize.x,
        row * pieceSize.y,
      );
      slotPositions.add(pos);
    }

    final List<int> shuffledSlots = List.generate(totalPieces, (index) => index)..shuffle(Random(levelSpec.seed.hashCode));

    for (int homeIndex = 0; homeIndex < totalPieces; homeIndex++) {
      final row = homeIndex ~/ levelSpec.cols;
      final col = homeIndex % levelSpec.cols;
      final localPath = grid.getPiecePath(row, col).shift(Offset(-col * pieceSize.x, -row * pieceSize.y));
      final currentSlot = shuffledSlots[homeIndex];
      
      final piece = PieceComponent(
        homeIndex: homeIndex,
        currentSlot: homeIndex,
        position: slotPositions[homeIndex].clone(),
        size: pieceSize,
        clipPath: localPath,
        rows: levelSpec.rows,
        cols: levelSpec.cols,
      );
      puzzleWorld.add(piece);
      
      Future.delayed(Duration(milliseconds: 500 + homeIndex * 50), () {
        if (!isRemoved) {
          piece.slideTo(slotPositions[currentSlot], currentSlot);
        }
      });
    }

    movesText = TextComponent(
      text: 'Moves: 0 / ${levelSpec.maxMoves}',
      position: Vector2(puzzleSize.x / 2, puzzleSize.y + 75),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 32,
          fontWeight: FontWeight.w300,
          letterSpacing: 2,
        ),
      ),
    );
    puzzleWorld.add(movesText);
  }

  void triggerHint() {
    if (isComplete || isFailed || showHints || hintsRemaining <= 0) return;
    
    showHints = true;
    hintsRemaining--;
    HapticFeedback.mediumImpact();
    
    // Auto-disable hint after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      showHints = false;
    });
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isComplete && !isFailed) {
      background.update(dt);
    }
  }

  void onPieceSlide(PieceComponent piece, SlideDirection direction) {
    if (isComplete || isFailed || puzzleWorld.children.query<PieceComponent>().any((p) => p.isAnimating)) return;

    final currentRow = piece.currentSlot ~/ levelSpec.cols;
    final currentCol = piece.currentSlot % levelSpec.cols;
    
    int targetRow = currentRow;
    int targetCol = currentCol;

    switch (direction) {
      case SlideDirection.up: targetRow--; break;
      case SlideDirection.down: targetRow++; break;
      case SlideDirection.left: targetCol--; break;
      case SlideDirection.right: targetCol++; break;
    }

    if (targetRow < 0 || targetRow >= levelSpec.rows || targetCol < 0 || targetCol >= levelSpec.cols) {
      return; 
    }

    final targetSlot = targetRow * levelSpec.cols + targetCol;
    final otherPiece = puzzleWorld.children.query<PieceComponent>().firstWhere((p) => p.currentSlot == targetSlot);
    
    final oldSlot = piece.currentSlot;
    final oldPosition = slotPositions[oldSlot].clone();
    final targetPosition = slotPositions[targetSlot].clone();

    piece.slideTo(targetPosition, targetSlot);
    otherPiece.slideTo(oldPosition, oldSlot);

    movesUsed++;
    movesText.text = 'Moves: $movesUsed / ${levelSpec.maxMoves}';
    
    HapticFeedback.lightImpact();

    _checkCompletion();
    
    if (!isComplete && movesUsed >= levelSpec.maxMoves) {
      _onLevelFailed();
    }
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

    buildContext!.read<AppState>().completeLevel(levelNumber);
    
    final solvedText = TextComponent(
      text: 'LEVEL $levelNumber SOLVED!',
      position: puzzleSize / 2,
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
    )..priority = 200;

    puzzleWorld.add(solvedText);
    
    solvedText.add(ScaleEffect.to(
      Vector2.all(1.1),
      EffectController(duration: 0.5, alternate: true, infinite: true, curve: Curves.easeInOut),
    ));
  }

  void _onLevelFailed() {
    if (isFailed || isComplete) return;
    isFailed = true;

    final failedText = TextComponent(
      text: 'OUT OF MOVES',
      position: puzzleSize / 2,
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.redAccent,
          fontSize: 64,
          fontWeight: FontWeight.bold,
        ),
      ),
    )..priority = 200;

    puzzleWorld.add(failedText);
  }
}
