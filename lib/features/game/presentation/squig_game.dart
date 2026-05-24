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
  
  static const double logicalSize = 900.0;
  
  bool isComplete = false;
  final Vector2 puzzleSize = Vector2.all(logicalSize);
  late Vector2 pieceSize;
  late MovingBackground background;
  
  final List<Vector2> slotPositions = [];
  final World puzzleWorld = World();

  SquigGame({required this.puzzleId});

  @override
  Color backgroundColor() => const Color(0xFF121212);

  @override
  Future<void> onLoad() async {
    camera = CameraComponent.withFixedResolution(
      width: logicalSize,
      height: logicalSize,
      world: puzzleWorld,
    );
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.anchor = Anchor.topLeft;
    add(camera);
    add(puzzleWorld);

    pieceSize = puzzleSize / 3;

    final appState = buildContext!.read<AppState>();
    background = MovingBackground(
      puzzleSize: puzzleSize, 
      seed: puzzleId,
      appState: appState,
    );
    await background.onLoad();

    for (int i = 0; i < 9; i++) {
      final row = i ~/ 3;
      final col = i % 3;
      final pos = Vector2(
        col * pieceSize.x,
        row * pieceSize.y,
      );
      slotPositions.add(pos);
    }

    final List<int> shuffledSlots = List.generate(9, (index) => index)..shuffle(Random(puzzleId.hashCode));

    for (int homeIndex = 0; homeIndex < 9; homeIndex++) {
      final currentSlot = shuffledSlots[homeIndex];
      
      final piece = PieceComponent(
        homeIndex: homeIndex,
        currentSlot: homeIndex,
        position: slotPositions[homeIndex].clone(),
        size: pieceSize,
      );
      puzzleWorld.add(piece);
      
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
      background.update(dt);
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

    background.appState.completeLevel(puzzleId);
    
    final solvedText = TextComponent(
      text: 'SOLVED!',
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
      Vector2.all(1.2),
      EffectController(duration: 0.5, alternate: true, infinite: true, curve: Curves.easeInOut),
    ));
  }
}
