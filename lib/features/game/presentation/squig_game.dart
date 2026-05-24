import 'dart:math';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' show Curves, TextStyle, Shadow;
import 'package:provider/provider.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/moving_background.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  
  bool isComplete = false;
  late Vector2 puzzleSize;
  late Vector2 pieceSize;
  late MovingBackground background;
  
  final List<Vector2> slotPositions = [];

  SquigGame({required this.puzzleId});

  @override
  Color backgroundColor() => const Color(0xFF121212);

  @override
  Future<void> onLoad() async {
    // Force Flame to use top-left as (0,0) to match the Flutter container
    camera.viewfinder.anchor = Anchor.topLeft;

    // 1. Game size is already a perfect square due to GameScreen's Center logic.
    puzzleSize = size.clone();
    pieceSize = puzzleSize / 3;

    // 2. Initialize Background
    background = MovingBackground(puzzleSize: puzzleSize, seed: puzzleId);
    await background.onLoad();

    // 3. Setup Slot Positions
    for (int i = 0; i < 9; i++) {
      final row = i ~/ 3;
      final col = i % 3;
      final pos = Vector2(
        col * pieceSize.x + pieceSize.x / 2,
        row * pieceSize.y + pieceSize.y / 2,
      );
      slotPositions.add(pos);
    }

    // 4. Add Pieces and trigger shuffle animation
    final List<int> shuffledSlots = List.generate(9, (index) => index)..shuffle(Random(puzzleId.hashCode));

    for (int homeIndex = 0; homeIndex < 9; homeIndex++) {
      final currentSlot = shuffledSlots[homeIndex];
      
      final piece = PieceComponent(
        homeIndex: homeIndex,
        currentSlot: homeIndex, // Start at home for the intro animation
        position: slotPositions[homeIndex].clone(),
        size: pieceSize,
      );
      add(piece);
      
      // Slide to shuffled position
      Future.delayed(Duration(milliseconds: 500 + homeIndex * 50), () {
        if (!isRemoved) {
          piece.slideTo(slotPositions[currentSlot], currentSlot);
        }
      });
    }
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
    // Prevent overlapping animations
    if (children.query<PieceComponent>().any((p) => p.isAnimating)) return;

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

    final appState = buildContext?.read<AppState>();
    if (appState != null) {
      appState.completeLevel(puzzleId);
    }
    
    final solvedText = TextComponent(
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
    )..priority = 200;

    add(solvedText);
    
    solvedText.add(ScaleEffect.to(
      Vector2.all(1.2),
      EffectController(duration: 0.5, alternate: true, infinite: true, curve: Curves.easeInOut),
    ));
  }
}
