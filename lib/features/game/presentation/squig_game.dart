import 'dart:math';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart' show Curves, TextStyle, Colors;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/domain/models/level_spec.dart';
import 'package:squig/domain/models/level_glyph.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/moving_background.dart';
import 'package:squig/features/game/presentation/dvd_block.dart';
import 'package:squig/features/generation/application/level_engine.dart';
import 'package:squig/features/generation/domain/squiggle_grid.dart';
import 'package:squig/core/utils/audio_service.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  /// Zen: endless relaxed play. No move limit, no fail, no stars, no progress saved.
  final bool zen;
  late final int levelNumber;
  late final LevelSpec levelSpec;
  
  static const double logicalSize = 900.0;
  static const double hudSpace = 200.0;
  
  bool isComplete = false;
  bool isFailed = false;
  bool isShuffling = true;
  bool _minorKey = false;
  int movesUsed = 0;
  
  bool showHints = false;
  int hintsRemaining = 3;

  final Vector2 puzzleSize = Vector2.all(logicalSize);
  late Vector2 pieceSize;
  late MovingBackground background;
  late DvdBlock dvdBlock;
  late SquiggleGrid grid;
  
  final List<Vector2> slotPositions = [];
  final World puzzleWorld = World();
  late TextComponent footerText;

  final Random _rng = Random();
  
  Picture? _cachedSlatPicture;
  int _lastMovesUsedForCache = -1;

  SquigGame({required this.puzzleId, this.zen = false}) {
    levelNumber = int.tryParse(puzzleId) ?? 1;
    levelSpec = LevelEngine.generate(levelNumber);
  }

  @override
  Color backgroundColor() => Colors.transparent;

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
    // HUD lives in world space so the fixed-resolution camera scales it with the grid.
    puzzleWorld.add(_MovesHud());

    pieceSize = Vector2(puzzleSize.x / levelSpec.cols, puzzleSize.y / levelSpec.rows);

    background = MovingBackground(
      puzzleSize: puzzleSize, 
      levelSpec: levelSpec,
    );
    await background.onLoad();

    dvdBlock = DvdBlock(
      bounds: puzzleSize,
      color: levelSpec.theme.lineColor,
      glyph: LevelGlyph.forLevel(levelNumber),
      seed: levelSpec.seed.hashCode,
    );

    final themeMap = {
      0: 'classic', 1: 'cyber', 2: 'neon', 3: 'ocean', 4: 'jungle', 5: 'desert',
    };
    final themeName = themeMap[((levelNumber - 1) ~/ 5) % 6] ?? 'classic';
    _minorKey = AudioService.isMinorTheme(themeName);
    AudioService.startAmbient(themeName);

    _setupPuzzle();
  }

  @override
  void onRemove() {
    AudioService.stopAmbient();
    _cachedSlatPicture?.dispose();
    _cachedSlatPicture = null;
    super.onRemove();
  }

  void _setupPuzzle() {
    isShuffling = true;
    movesUsed = 0;
    _lastMovesUsedForCache = -1;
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
    final movableHomeIndices = <int>[];
    final movableTargetSlots = <int>[];
    for (int i = 0; i < totalPieces; i++) {
      if (!levelSpec.lockedIndices.contains(i)) {
        movableHomeIndices.add(i);
        movableTargetSlots.add(i);
      }
    }
    movableTargetSlots.shuffle(Random());
    
    final finalShuffledMap = <int, int>{};
    for (int idx in levelSpec.lockedIndices) { finalShuffledMap[idx] = idx; }
    for (int i = 0; i < movableHomeIndices.length; i++) {
      finalShuffledMap[movableHomeIndices[i]] = movableTargetSlots[i];
    }

    for (int homeIndex = 0; homeIndex < totalPieces; homeIndex++) {
      final row = homeIndex ~/ levelSpec.cols;
      final col = homeIndex % levelSpec.cols;
      final localPath = grid.getPiecePath(row, col).shift(Offset(-col * pieceSize.x, -row * pieceSize.y));
      final isLocked = levelSpec.lockedIndices.contains(homeIndex);
      
      final piece = PieceComponent(
        homeIndex: homeIndex,
        currentSlot: homeIndex,
        position: Vector2(puzzleSize.x / 2, puzzleSize.y / 2),
        size: pieceSize,
        clipPath: localPath,
        rows: levelSpec.rows,
        cols: levelSpec.cols,
        isLocked: isLocked,
      )..scale = Vector2.zero();
      
      puzzleWorld.add(piece);
      
      piece.add(SequenceEffect([
        ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.6, curve: Curves.elasticOut, startDelay: homeIndex * 0.05)),
        MoveToEffect(slotPositions[homeIndex], EffectController(duration: 0.4, curve: Curves.easeOutCubic)),
      ], onComplete: () {
        AudioService.playNote(_noteFor(homeIndex), volume: 0.25);
        spawnParticles(slotPositions[homeIndex] + pieceSize / 2, count: 5);
      }));
    }

    Future.delayed(Duration(milliseconds: 1000 + totalPieces * 50), () async {
      if (!isRemoved) {
        final pieces = puzzleWorld.children.query<PieceComponent>();
        final List<Future> arrivals = [];
        for (var piece in pieces) {
          final targetSlot = finalShuffledMap[piece.homeIndex]!;
          if (targetSlot != piece.currentSlot) {
            arrivals.add(piece.slideTo(slotPositions[targetSlot], targetSlot));
          }
        }
        if (arrivals.isNotEmpty) await Future.wait(arrivals);
        if (!isRemoved) {
          isShuffling = false;
          camera.viewfinder.add(MoveEffect.by(Vector2(0, 10), EffectController(duration: 0.1, reverseDuration: 0.1, curve: Curves.bounceIn)));
          HapticFeedback.heavyImpact();
          AudioService.playShuffleThud();
          spawnParticles(puzzleSize / 2, count: 30, radius: 400);
          _updateAudioIntensity();
        }
      }
    });

    if (puzzleWorld.children.query<TextComponent>().isEmpty) {
      footerText = TextComponent(
        text: 'Harmonize the topology'.toUpperCase(),
        position: Vector2(puzzleSize.x / 2, puzzleSize.y + 140),
        anchor: Anchor.center,
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.white12, 
            fontSize: 18,
            fontWeight: FontWeight.w400,
            letterSpacing: 4,
          ),
        ),
      );
      puzzleWorld.add(footerText);
    }
  }

  void onPieceSlide(PieceComponent piece, SlideDirection direction) {
    if (isComplete || isFailed || isShuffling || piece.isLocked || puzzleWorld.children.query<PieceComponent>().any((p) => p.isAnimating)) return;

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

    if (targetRow < 0 || targetRow >= levelSpec.rows || targetCol < 0 || targetCol >= levelSpec.cols) return; 

    final targetSlot = targetRow * levelSpec.cols + targetCol;
    final otherPiece = puzzleWorld.children.query<PieceComponent>().firstWhere((p) => p.currentSlot == targetSlot);
    
    if (otherPiece.isLocked) {
      HapticFeedback.vibrate();
      return;
    }

    final oldSlot = piece.currentSlot;
    final oldPosition = slotPositions[oldSlot].clone();
    final targetPosition = slotPositions[targetSlot].clone();

    piece.slideTo(targetPosition, targetSlot);
    otherPiece.slideTo(oldPosition, oldSlot);

    movesUsed++;
    
    HapticFeedback.lightImpact();
    final landedHome = [piece, otherPiece].where((p) => p.currentSlot == p.homeIndex);
    if (landedHome.isEmpty) {
      AudioService.playNote(_noteFor(piece.homeIndex));
    } else {
      for (final p in landedHome) {
        AudioService.playSnap(_noteFor(p.homeIndex));
      }
    }
    spawnParticles(targetPosition + pieceSize / 2, count: 12);

    _updateAudioIntensity();
    _checkCompletion();
    if (!zen && !isComplete && movesUsed >= levelSpec.maxMoves) _onLevelFailed();
  }

  void debugSolve() {
    if (isComplete || isFailed) return;
    final pieces = puzzleWorld.children.query<PieceComponent>();
    final List<Future> arrivals = [];
    for (var piece in pieces) {
      if (piece.currentSlot != piece.homeIndex) {
        arrivals.add(piece.slideTo(slotPositions[piece.homeIndex], piece.homeIndex));
      }
    }
    Future.wait(arrivals).then((_) {
      _updateAudioIntensity();
      _checkCompletion();
    });
  }

  void _updateAudioIntensity() {
    final pieces = puzzleWorld.children.query<PieceComponent>();
    final correctCount = pieces.where((p) => p.currentSlot == p.homeIndex).length;
    final progress = correctCount / pieces.length;
    AudioService.updateAmbientIntensity(progress);
  }

  void spawnParticles(Vector2 position, {int count = 10, double radius = 50}) {
    puzzleWorld.add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: count,
          lifespan: 0.8,
          generator: (i) => AcceleratedParticle(
            acceleration: Vector2(0, 200),
            speed: Vector2((_rng.nextDouble() - 0.5) * radius * 4, (_rng.nextDouble() - 0.5) * radius * 4),
            position: position.clone(),
            child: CircleParticle(
              radius: 1.0 + _rng.nextDouble() * 2.0,
              paint: Paint()..color = levelSpec.theme.lineColor.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  int _noteFor(int homeIndex) =>
      AudioService.noteFor(homeIndex: homeIndex, cols: levelSpec.cols, minor: _minorKey);

  void retry() {
    overlays.remove('Solved');
    overlays.remove('Failed');
    _setupPuzzle();
  }

  /// Allowed during the intro shuffle too; hints are not refilled by [retry].
  void triggerHint() {
    if (isComplete || isFailed || showHints || hintsRemaining <= 0) return;
    showHints = true;
    hintsRemaining--;
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(seconds: 3), () { showHints = false; });
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isComplete && !isFailed) {
      background.update(dt);
      dvdBlock.update(dt);
    }
  }

  void _checkCompletion() {
    final pieces = puzzleWorld.children.query<PieceComponent>();
    if (pieces.every((p) => p.currentSlot == p.homeIndex)) _onPuzzleComplete();
  }

  void _onPuzzleComplete() {
    if (isComplete) return;
    isComplete = true;

    if (!zen) {
      int stars = 1;
      if (movesUsed <= levelSpec.maxMoves * 0.5) {
        stars = 3;
      } else if (movesUsed <= levelSpec.maxMoves * 0.8) {
        stars = 2;
      }
      buildContext!.read<AppState>().completeLevel(levelNumber, movesUsed, stars);
    }
    
    overlays.add('Solved');
    AudioService.playResolve(_minorKey ? 0 : 1);
    spawnParticles(puzzleSize / 2, count: 50, radius: 600);

    final pieces = puzzleWorld.children.query<PieceComponent>();
    for (var piece in pieces) {
      piece.add(ScaleEffect.to(Vector2.all(1.05), EffectController(duration: 0.3, alternate: true, repeatCount: 1)));
    }
  }

  void _onLevelFailed() {
    if (isFailed || isComplete) return;
    isFailed = true;
    overlays.add('Failed');
    AudioService.playFail();
  }

  void renderHud(Canvas canvas) {
    // OPTIMIZED HUD RENDERING
    if (movesUsed != _lastMovesUsedForCache || _cachedSlatPicture == null) {
      _lastMovesUsedForCache = movesUsed;
      _cachedSlatPicture?.dispose();
      final recorder = PictureRecorder();
      final hudCanvas = Canvas(recorder);
      _drawGlowSlatsToCanvas(hudCanvas);
      _cachedSlatPicture = recorder.endRecording();
    }
    
    if (_cachedSlatPicture != null) {
      canvas.drawPicture(_cachedSlatPicture!);
    }
  }

  void _drawGlowSlatsToCanvas(Canvas canvas) {
    final textPainter = TextPaint(
      style: const TextStyle(
        color: Colors.white70, 
        fontSize: 24, 
        fontWeight: FontWeight.bold, 
        fontFamily: 'JetBrains Mono'
      )
    );
    if (zen) {
      textPainter.render(canvas, "MOVES: $movesUsed", Vector2(puzzleSize.x / 2, puzzleSize.y + 100), anchor: Anchor.center);
      return;
    }

    final total = levelSpec.maxMoves;
    final remaining = (total - movesUsed).clamp(0, total);
    final progress = remaining / total;
    
    final slatWidth = (puzzleSize.x - 100 - 9 * 8) / 10;
    final startX = 50.0;
    final y = puzzleSize.y + 60.0;

    for (int i = 0; i < 10; i++) {
      final isActive = (i / 10) < progress;
      final paint = Paint()
        ..color = isActive ? const Color(0xFF00DDDD) : const Color(0xFF2E3636)
        ..style = PaintingStyle.fill;

      if (isActive) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(startX + i * (slatWidth + 8), y, slatWidth, 6), const Radius.circular(3)),
          Paint()..color = const Color(0xFF00DDDD).withValues(alpha: 0.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        );
      }
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(startX + i * (slatWidth + 8), y, slatWidth, 6), const Radius.circular(3)),
        paint
      );
    }

    textPainter.render(canvas, "MOVES: $movesUsed / $total", Vector2(puzzleSize.x / 2, y + 40), anchor: Anchor.center);
  }
}

class _MovesHud extends Component with HasGameReference<SquigGame> {
  @override
  void render(Canvas canvas) => game.renderHud(canvas);
}
