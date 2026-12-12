import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:material_ui/material_ui.dart' show Curve, Curves, TextStyle, Colors, FontWeight, LinearGradient, Alignment, Icons;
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
  /// One swap per drag: set once this drag has tried a slide.
  bool _committed = false;
  /// 0..1, eased toward [isPressed]; drives the lift.
  double _lift = 0;
  /// 1 -> 0 over the landed-home pulse.
  double _pulse = 0;

  // Per piece: TextPaint's small layout cache thrashes when shared by many numbers.
  late final TextPaint _hintText = _hintPaint(Colors.white70);
  late final TextPaint _hintTextHome = _hintPaint(const Color(0xFF00FFCC));
  static TextPaint _hintPaint(Color color) => TextPaint(
        style: TextStyle(
          color: color,
          fontSize: 40,
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      );
  static final String _lockGlyph = String.fromCharCode(Icons.lock.codePoint);

  // Size never changes after construction, so these are built once on first render.
  late final Rect _rect = Rect.fromLTWH(0, 0, size.x, size.y);
  late final RRect _rrect = RRect.fromRectAndRadius(_rect, const Radius.circular(20));
  late final Vector2 _center = size / 2;
  late final Paint _glassPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.fromRGBO(255, 255, 255, 0.15),
        Color.fromRGBO(255, 255, 255, 0.05),
        Color.fromRGBO(0, 221, 221, 0.08),
      ],
    ).createShader(_rect);
  late final Paint _highlightPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  late final Path _highlightPath = Path()
    ..moveTo(20, 4)
    ..lineTo(size.x - 20, 4);
  late final TextPaint _lockText = TextPaint(
    style: TextStyle(
      fontFamily: Icons.lock.fontFamily,
      package: Icons.lock.fontPackage,
      fontSize: min(size.x, size.y) * 0.4,
      color: Colors.white38,
    ),
  );
  final Paint _scrimPaint = Paint()..color = Colors.black.withValues(alpha: 0.6);
  final Paint _borderPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6.0
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  final Paint _fadePaint = Paint();

  PieceComponent({
    required this.homeIndex,
    required this.currentSlot,
    required this.rows,
    required this.cols,
    required super.position,
    required super.size,
    required this.clipPath,
    this.isLocked = false,
  }) : super(anchor: Anchor.center);

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _committed = false;
    _dragDelta = Vector2.zero();
    if (!isLocked && !game.isShuffling && !game.isComplete && !game.isFailed) {
      isPressed = true;
      priority = 10;
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    // Locked and mid-slide pieces still report the swipe: the game nudges or queues it.
    if (_committed || game.isComplete || game.isFailed) return;
    
    _dragDelta += event.localDelta;

    if (_dragDelta.x.abs() > _swapThreshold) {
      _attemptSlide(_dragDelta.x > 0 ? SlideDirection.right : SlideDirection.left);
    } else if (_dragDelta.y.abs() > _swapThreshold) {
      _attemptSlide(_dragDelta.y > 0 ? SlideDirection.down : SlideDirection.up);
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    isPressed = false;
    _committed = false;
    _dragDelta = Vector2.zero();
    priority = 0;
    super.onDragEnd(event);
  }

  void _attemptSlide(SlideDirection direction) {
    _committed = true;
    game.onPieceSlide(this, direction);
  }

  Future<void> slideTo(
    Vector2 targetPosition,
    int newSlot, {
    double duration = 0.22,
    Curve curve = Curves.easeOutBack,
  }) {
    final completer = Completer<void>();
    _isAnimating = true;
    currentSlot = newSlot;
    
    add(MoveToEffect(
      targetPosition,
      EffectController(duration: duration, curve: curve),
      onComplete: () {
        position.setFrom(targetPosition); // drops any nudge that overlapped the slide
        _isAnimating = false;
        if (currentSlot == homeIndex && !game.isShuffling) _pulse = 1;
        completer.complete();
      },
    ));
    return completer.future;
  }

  /// Short bump toward [direction] and back: the move was refused.
  void nudge(SlideDirection direction) {
    final offset = switch (direction) {
      SlideDirection.up => Vector2(0, -8),
      SlideDirection.down => Vector2(0, 8),
      SlideDirection.left => Vector2(-8, 0),
      SlideDirection.right => Vector2(8, 0),
    };
    add(MoveEffect.by(offset, EffectController(duration: 0.06, alternate: true)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lift = (_lift + (isPressed ? dt / 0.09 : -dt / 0.12)).clamp(0.0, 1.0);
    if (_pulse > 0) _pulse = max(0.0, _pulse - dt / 0.14);
  }

  @override
  void render(Canvas canvas) {
    // Lift and landing pulse are drawn around the centre; hit area and effects keep scale 1.
    final k = game.reduceMotion
        ? 1.0
        : 1 + 0.05 * Curves.easeOut.transform(_lift) + (_pulse > 0 ? 0.06 * sin(pi * (1 - _pulse)) : 0);
    canvas.save();
    if (k != 1) {
      canvas.translate(_center.x, _center.y);
      canvas.scale(k);
      canvas.translate(-_center.x, -_center.y);
    }

    // 1. CLIPPING FOR BACKGROUND
    canvas.save();
    canvas.clipRRect(_rrect);
    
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
    canvas.drawRRect(_rrect, _glassPaint);

    // 3. INTERNAL HIGHLIGHT ARC (3D Feel)
    canvas.drawPath(_highlightPath, _highlightPaint);

    canvas.restore();

    // 4. BORDER & GLOW
    final hintAlpha = game.hintAlpha;
    final isCorrect = currentSlot == homeIndex;
    if (isLocked) {
      _borderPaint
        ..strokeWidth = 1.0
        ..color = Colors.brown.withValues(alpha: 0.8);
      canvas.drawRRect(_rrect, _scrimPaint);
      canvas.drawRRect(_rrect, _borderPaint);
      _lockText.render(canvas, _lockGlyph, _center, anchor: Anchor.center);
    } else {
      final base = isPressed ? const Color(0xFF00DDDD) : const Color(0x33C0C0C0);
      final hinted = isCorrect && hintAlpha > 0;
      _borderPaint
        ..strokeWidth = isPressed ? 2.5 : 1.0
        ..color = hinted ? Color.lerp(base, const Color(0xFF00FFCC), hintAlpha)! : base;

      if (isPressed || hinted) {
        // Outer Glow
        _glowPaint.color = _borderPaint.color.withValues(alpha: 0.3 * (isPressed ? 1 : hintAlpha));
        canvas.drawRRect(_rrect, _glowPaint);
      }
      
      canvas.drawRRect(_rrect, _borderPaint);
    }

    // 5. HINT NUMBERS
    if (hintAlpha > 0) {
      final fading = hintAlpha < 1;
      if (fading) {
        _fadePaint.color = Color.fromRGBO(0, 0, 0, hintAlpha);
        canvas.saveLayer(_rect, _fadePaint);
      }
      (isCorrect ? _hintTextHome : _hintText).render(
        canvas,
        '${homeIndex + 1}',
        _center,
        anchor: Anchor.center,
      );
      if (fading) canvas.restore();
    }

    canvas.restore();
  }
}
