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
import 'package:squig/core/utils/audio_service.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  late final int levelNumber;
  late final LevelSpec levelSpec;
  
  static const double logicalSize = 900.0;
  static const double hudSpace = 150.0;
  
  bool isComplete = false;
  bool isFailed = false;
  bool isShuffling = true;
  int movesUsed = 0;
  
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
  Color backgroundColor() => levelSpec.theme.backgroundColor;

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

    _setupPuzzle();
  }

  void _setupPuzzle() {
    isShuffling = true;
    movesUsed = 0;
    isComplete = false;
    isFailed = false;
    puzzleWorld.removeAll(puzzleWorld.children.query<PieceComponent>());
    
    if (slotPositions.isEmpty) {
      final totalPieces = levelSpec.rows * levelSpec.cols;
      for (int i = 0; i < totalPieces; i++) {
        final row = i ~/ levelSpec.cols;
        final col = i % levelSpec.cols;
        slotPositions.add(Vector2(col * pieceSize.x, row * pieceSize.y));
      }
    }

    grid = SquiggleGrid(
      rows: levelSpec.rows,
      cols: levelSpec.cols,
      width: puzzleSize.x,
      height: puzzleSize.y,
      seed: levelSpec.seed,
      style: levelSpec.edgeStyle,
    );

    final totalPieces = levelSpec.rows * levelSpec.cols;
    final List<int> shuffledSlots = List.generate(totalPieces, (index) => index)..shuffle(Random());

    // 1. FLY-IN ANIMATION
    for (int homeIndex = 0; homeIndex < totalPieces; homeIndex++) {
      final row = homeIndex ~/ levelSpec.cols;
      final col = homeIndex % levelSpec.cols;
      final localPath = grid.getPiecePath(row, col).shift(Offset(-col * pieceSize.x, -row * pieceSize.y));
      
      final piece = PieceComponent(
        homeIndex: homeIndex,
        currentSlot: homeIndex,
        position: Vector2(puzzleSize.x / 2, puzzleSize.y / 2),
        size: pieceSize,
        clipPath: localPath,
        rows: levelSpec.rows,
        cols: levelSpec.cols,
      )..scale = Vector2.zero();
      
      puzzleWorld.add(piece);
      
      piece.add(SequenceEffect([
        ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.6, curve: Curves.elasticOut, startDelay: homeIndex * 0.05)),
        MoveToEffect(slotPositions[homeIndex], EffectController(duration: 0.4, curve: Curves.easeOutCubic)),
      ], onComplete: () {
        // Play fly-in sound for each piece
        _safePlayAudio(AudioService.playFlyIn);
      }));
    }

    // 2. SHUFFLE ANIMATION (after fly-in)
    Future.delayed(Duration(milliseconds: 1000 + totalPieces * 50), () {
      if (!isRemoved) {
        final pieces = puzzleWorld.children.query<PieceComponent>();
        for (var piece in pieces) {
          final targetSlot = shuffledSlots[piece.homeIndex];
          piece.slideTo(slotPositions[targetSlot], targetSlot);
        }
        isShuffling = false;
        HapticFeedback.heavyImpact();
        _safePlayAudio(AudioService.playShuffleThud);
      }
    });

    if (children.query<TextComponent>().isEmpty) {
      movesText = TextComponent(
        text: 'Moves: 0 / ${levelSpec.maxMoves}',
        position: Vector2(puzzleSize.x / 2, puzzleSize.y + 75),
        anchor: Anchor.center,
        textRenderer: TextPaint(
          style: TextStyle(
            color: levelSpec.theme.lineColor.withValues(alpha: 0.7),
            fontSize: 32,
            fontWeight: FontWeight.w300,
            letterSpacing: 2,
          ),
        ),
      );
      puzzleWorld.add(movesText);
    } else {
      movesText.text = 'Moves: 0 / ${levelSpec.maxMoves}';
    }
  }

  void _safePlayAudio(Function playFunction) {
    try {
      playFunction();
    } catch (_) {
      // Ignore if files aren't present yet
    }
  }

  void retry() {
    overlays.remove('Solved');
    overlays.remove('Failed');
    _setupPuzzle();
  }

  void triggerHint() {
    if (isComplete || isFailed || isShuffling || showHints || hintsRemaining <= 0) return;
    
    showHints = true;
    hintsRemaining--;
    HapticFeedback.mediumImpact();
    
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
    if (isComplete || isFailed || isShuffling || puzzleWorld.children.query<PieceComponent>().any((p) => p.isAnimating)) return;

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
    _safePlayAudio(AudioService.playSlide);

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

    int stars = 1;
    if (movesUsed <= levelSpec.maxMoves * 0.5) {
      stars = 3;
    } else if (movesUsed <= levelSpec.maxMoves * 0.8) {
      stars = 2;
    }

    buildContext!.read<AppState>().completeLevel(levelNumber, movesUsed, stars);
    
    overlays.add('Solved');
    _safePlayAudio(AudioService.playVictory);

    final pieces = puzzleWorld.children.query<PieceComponent>();
    for (var piece in pieces) {
      piece.add(ScaleEffect.to(Vector2.all(1.05), EffectController(duration: 0.3, alternate: true, repeatCount: 1)));
    }
  }

  void _onLevelFailed() {
    if (isFailed || isComplete) return;
    isFailed = true;
    overlays.add('Failed');
  }
}
