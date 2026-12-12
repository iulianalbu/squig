import 'dart:async';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' show Curves, TextStyle, Colors, FontWeight, LinearGradient, Alignment;
import 'package:squig/features/game/presentation/squig_game.dart';

enum SlideDirection { up, down, left, right }

class PieceComponent extends PositionComponent with DragCallbacks, HasGameReference<SquigGame> {
  final int homeIndex; 
  final int rows;
  final int cols;
  int currentSlot;    
  final Path clipPath;
  final bool isLocked; 
  
  bool _isAnimating = false;
  bool get isAnimating => _isAnimating;
  
  bool isPressed = false;
  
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
    this.isLocked = false,
  }) : super(anchor: Anchor.topLeft);

  @override
  void onDragStart(DragStartEvent event) {
    isPressed = true;
    super.onDragStart(event);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (game.isComplete || game.isFailed || _isAnimating || isLocked) return;
    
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
    isPressed = false;
    _dragDelta = Vector2.zero();
    super.onDragEnd(event);
  }

  void _attemptSlide(SlideDirection direction) {
    game.onPieceSlide(this, direction);
  }

  Future<void> slideTo(Vector2 targetPosition, int newSlot) {
    final completer = Completer<void>();
    _isAnimating = true;
    currentSlot = newSlot;
    
    add(MoveToEffect(
      targetPosition,
      EffectController(duration: 0.2, curve: Curves.easeOutCubic),
      onComplete: () {
        _isAnimating = false;
        completer.complete();
      },
    ));
    return completer.future;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    // 1. CLIPPING FOR BACKGROUND
    canvas.save();
    canvas.clipRRect(rrect);
    
    final homeRow = homeIndex ~/ cols;
    final homeCol = homeIndex % cols;
    final homeTopLeftX = homeCol * size.x;
    final homeTopLeftY = homeRow * size.y;

    canvas.save();
    canvas.translate(-homeTopLeftX, -homeTopLeftY);
    game.background.render(canvas);
    game.dvdBlock.render(canvas);
    canvas.restore();
    
    // 2. LIQUID GLASS OVERLAY (Gradient & Inset)
    final glassPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.fromRGBO(255, 255, 255, 0.15),
          Color.fromRGBO(255, 255, 255, 0.05),
          Color.fromRGBO(0, 221, 221, 0.08),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, glassPaint);

    // 3. INTERNAL HIGHLIGHT ARC (3D Feel)
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(
      Path()
        ..moveTo(20, 4)
        ..lineTo(size.x - 20, 4),
      highlightPaint,
    );

    canvas.restore();

    // 4. BORDER & GLOW
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isPressed ? 2.5 : 1.0;

    if (isLocked) {
      borderPaint.color = Colors.brown.withValues(alpha: 0.8);
      canvas.drawRRect(rrect, Paint()..color = Colors.black.withValues(alpha: 0.4));
      canvas.drawRRect(rrect, borderPaint);
      final textPainter = TextPaint(style: const TextStyle(fontSize: 24, color: Colors.white38));
      textPainter.render(canvas, "X", Vector2(size.x - 15, 15), anchor: Anchor.center);
    } else {
      final isCorrect = currentSlot == homeIndex;
      final showSuccess = game.showHints && isCorrect;
      
      borderPaint.color = showSuccess 
          ? const Color(0xFF00FFCC) 
          : isPressed 
              ? const Color(0xFF00DDDD) 
              : const Color(0xFFC0C0C0).withValues(alpha: 0.2);

      if (isPressed || showSuccess) {
        // Outer Glow
        final glowPaint = Paint()
          ..color = borderPaint.color.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        canvas.drawRRect(rrect, glowPaint);
      }
      
      canvas.drawRRect(rrect, borderPaint);
    }

    // 5. HINT NUMBERS
    if (game.showHints) {
      final textStyle = TextStyle(
        color: currentSlot == homeIndex ? const Color(0xFF00FFCC) : Colors.white70,
        fontSize: 40,
        fontWeight: FontWeight.bold,
        shadows: [
          const Shadow(color: Colors.black, blurRadius: 4),
        ]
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
