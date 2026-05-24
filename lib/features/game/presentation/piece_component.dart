import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' show Curves;
import 'package:squig/features/game/presentation/squig_game.dart';

enum SlideDirection { up, down, left, right }

class PieceComponent extends PositionComponent with DragCallbacks, HasGameReference<SquigGame> {
  final int homeIndex; // The slot this piece belongs to (0-8)
  int currentSlot;    // The slot this piece is currently sitting in
  
  bool _isAnimating = false;
  bool get isAnimating => _isAnimating;
  
  Vector2 _dragDelta = Vector2.zero();
  static const double _swapThreshold = 30.0;

  PieceComponent({
    required this.homeIndex,
    required this.currentSlot,
    required super.position,
    required super.size,
  }) : super(anchor: Anchor.topLeft);

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (game.isComplete || _isAnimating) return;
    
    _dragDelta += event.localDelta;

    // Detect direction and trigger slide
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
      EffectController(duration: 0.25, curve: Curves.easeInOutCubic),
      onComplete: () {
        _isAnimating = false;
      },
    ));
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.clipRect(rect);

    final homeRow = homeIndex ~/ 3;
    final homeCol = homeIndex % 3;
    final homeTopLeftX = homeCol * size.x;
    final homeTopLeftY = homeRow * size.y;

    canvas.save();
    canvas.translate(-homeTopLeftX, -homeTopLeftY);
    game.background.render(canvas);
    canvas.restore();

    // Subtle dark border for puzzle structure
    final borderPaint = Paint()
      ..color = const Color(0xFF333333)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRect(rect, borderPaint);
  }
}
