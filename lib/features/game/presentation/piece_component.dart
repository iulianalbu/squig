import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' show Curves, TextStyle, Colors, FontWeight;
import 'package:squig/features/game/presentation/squig_game.dart';

enum SlideDirection { up, down, left, right }

class PieceComponent extends PositionComponent with DragCallbacks, HasGameReference<SquigGame> {
  final int homeIndex; 
  final int rows;
  final int cols;
  int currentSlot;    
  final Path clipPath;
  
  bool _isAnimating = false;
  bool get isAnimating => _isAnimating;
  
  Vector2 _dragDelta = Vector2.zero();
  static const double _swapThreshold = 30.0;

  PieceComponent({
    required this.homeIndex,
    required this.currentSlot,
    required this.rows,
    required this.cols,
    required super.position,
    required super.size,
    required this.clipPath,
  }) : super(anchor: Anchor.topLeft);

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (game.isComplete || game.isFailed || _isAnimating) return;
    
    _dragDelta += event.localDelta;

    if (_dragDelta.x.abs() > _swapThreshold) {
      final direction = _dragDelta.x > 0 ? SlideDirection.right : SlideDirection.left;
      _attemptSlide(direction);
      _dragDelta = Vector2.zero();
    } else if (_dragDelta.y.abs() > _swapThreshold) {
      final direction = _dragDelta.y > 0 ? SlideDirection.down : SlideDirection.up;
      _attemptSlide(direction);
      _dragDelta = Vector2.zero();
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    _dragDelta = Vector2.zero();
    super.onDragEnd(event);
  }

  void _attemptSlide(SlideDirection direction) {
    game.onPieceSlide(this, direction);
  }

  Future<void> slideTo(Vector2 targetPosition, int newSlot) async {
    _isAnimating = true;
    currentSlot = newSlot;
    
    add(MoveToEffect(
      targetPosition,
      EffectController(duration: 0.2, curve: Curves.easeOutCubic),
      onComplete: () {
        _isAnimating = false;
      },
    ));
  }

  @override
  void render(Canvas canvas) {
    canvas.clipPath(clipPath);

    final homeRow = homeIndex ~/ cols;
    final homeCol = homeIndex % cols;
    final homeTopLeftX = homeCol * size.x;
    final homeTopLeftY = homeRow * size.y;

    canvas.save();
    canvas.translate(-homeTopLeftX, -homeTopLeftY);
    game.background.render(canvas);
    canvas.restore();

    // Subtle dark border following the clip path
    final borderPaint = Paint()
      ..color = const Color(0xFF333333)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    // If piece is in correct spot and hints are on, show a green border
    if (game.showHints && currentSlot == homeIndex) {
      borderPaint.color = Colors.greenAccent;
      borderPaint.strokeWidth = 4.0;
    }
    
    canvas.drawPath(clipPath, borderPaint);

    // Render piece index if hints are active
    if (game.showHints) {
      final textStyle = TextStyle(
        color: currentSlot == homeIndex ? Colors.greenAccent : Colors.white70,
        fontSize: 40,
        fontWeight: FontWeight.bold,
      );
      final textPainter = TextPaint(style: textStyle);
      textPainter.render(
        canvas, 
        '${homeIndex + 1}', 
        Vector2(size.x / 2, size.y / 2),
        anchor: Anchor.center,
      );
    }
  }
}
