import 'dart:math';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/particles.dart';
import 'package:material_ui/material_ui.dart' show Curves, TextStyle, Colors, MediaQuery;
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
import 'package:squig/core/utils/haptics.dart';

class SquigGame extends FlameGame {
  final String puzzleId;
  /// Zen: endless relaxed play. No move limit, no fail, no stars, no progress saved.
  final bool zen;
  late final int levelNumber;
  late final LevelSpec levelSpec;

  static const double logicalSize = 900.0;
  static const double hudSpace = 200.0;
  static final String _footerLabel = 'Harmonize the topology'.toUpperCase();
  static final String _tutorialLabel = 'Drag a tile onto its neighbour to swap'.toUpperCase();

  bool isComplete = false;
  bool isFailed = false;
  bool isShuffling = true;
  /// Reduce Motion: no shake, scale-in, particles or win wave; background stands still.
  bool reduceMotion = false;
  bool _minorKey = false;
  int movesUsed = 0;

  bool showHints = false;
  /// 0..1, eased toward [showHints] in [update].
  double hintAlpha = 0;
  int hintsRemaining = 3;

  final Vector2 puzzleSize = Vector2.all(logicalSize);
  late Vector2 pieceSize;
  // Lazy, so onRemove can dispose them even if onLoad never got this far.
  late final MovingBackground background = MovingBackground(
    puzzleSize: puzzleSize,
    levelSpec: levelSpec,
  );
  late final DvdBlock dvdBlock = DvdBlock(
    bounds: puzzleSize,
    color: levelSpec.theme.lineColor,
    glyph: LevelGlyph.forLevel(levelNumber),
    seed: levelSpec.seed.hashCode,
  );
  late SquiggleGrid grid;

  /// Slot centres (pieces are centre-anchored).
  final List<Vector2> slotPositions = [];
  final World puzzleWorld = World();
  late TextComponent footerText;

  final Random _rng = Random();

  Picture? _cachedSlatPicture;
  int _lastMovesUsedForCache = -1;

  /// Live pieces of the current round (the world may still hold the old round's pending removals).
  final List<PieceComponent> _pieces = [];
  late Map<int, int> _shuffledMap;
  /// Bumped by every setup so timers and awaits from an older round do nothing.
  int _round = 0;
  bool _shuffleStarted = false;
  _IntroSkip? _introSkip;
  /// One swipe that came in while a slide was running; replayed when it lands.
  (PieceComponent, SlideDirection)? _pendingSlide;
  /// Set once the result overlay is up: background and glyph stop.
  bool _frozen = false;
  /// First-run drag-to-swap teaching, until the first successful swap.
  bool _tutorial = false;
  CircleComponent? _ghost;

  SquigGame({required this.puzzleId, this.zen = false}) {
    levelNumber = int.tryParse(puzzleId) ?? 1;
    levelSpec = LevelEngine.generate(levelNumber);
  }

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    final context = buildContext;
    if (context != null) {
      reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      _tutorial = !zen && levelNumber == 1 && context.read<AppState>().completedLevelsCount == 0;
    }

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

    await background.onLoad();
    if (isRemoved) return; // left while the pattern was drawing

    final themeMap = {
      0: 'classic', 1: 'cyber', 2: 'neon', 3: 'ocean', 4: 'jungle', 5: 'desert',
    };
    final themeName = themeMap[((levelNumber - 1) ~/ 5) % 6] ?? 'classic';
    _minorKey = AudioService.isMinorTheme(themeName);
    AudioService.startAmbient(themeName, owner: this);

    footerText = TextComponent(
      text: _footerLabel,
      position: Vector2(puzzleSize.x / 2, puzzleSize.y + 140),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF839493),
          fontSize: 18,
          fontWeight: FontWeight.w400,
          letterSpacing: 4,
        ),
      ),
    );
    puzzleWorld.add(footerText);

    _setupPuzzle(intro: !reduceMotion);
  }

  @override
  void onRemove() {
    AudioService.stopAmbient(owner: this);
    _cachedSlatPicture?.dispose();
    _cachedSlatPicture = null;
    background.dispose();
    dvdBlock.dispose();
    super.onRemove();
  }

  /// [intro] plays the build-up (scale-in, fly to home) before the shuffle; otherwise the
  /// board appears solved and shuffles straight away.
  void _setupPuzzle({bool intro = true}) {
    _round++;
    _shuffleStarted = false;
    _pendingSlide = null;
    _frozen = false;
    isShuffling = true;
    movesUsed = 0;
    _lastMovesUsedForCache = -1;
    isComplete = false;
    isFailed = false;
    puzzleWorld.removeAll(_pieces);
    _pieces.clear();
    _introSkip?.removeFromParent();
    _introSkip = null;
    _removeGhost();

    if (slotPositions.isEmpty) {
      final totalPieces = levelSpec.rows * levelSpec.cols;
      for (int i = 0; i < totalPieces; i++) {
        final row = i ~/ levelSpec.cols;
        final col = i % levelSpec.cols;
        slotPositions.add(Vector2((col + 0.5) * pieceSize.x, (row + 0.5) * pieceSize.y));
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

    _shuffledMap = <int, int>{};
    for (int idx in levelSpec.lockedIndices) { _shuffledMap[idx] = idx; }
    for (int i = 0; i < movableHomeIndices.length; i++) {
      _shuffledMap[movableHomeIndices[i]] = movableTargetSlots[i];
    }

    final stagger = min(0.05, 0.4 / totalPieces);
    for (int homeIndex = 0; homeIndex < totalPieces; homeIndex++) {
      final row = homeIndex ~/ levelSpec.cols;
      final col = homeIndex % levelSpec.cols;
      final localPath = grid.getPiecePath(row, col).shift(Offset(-col * pieceSize.x, -row * pieceSize.y));
      final isLocked = levelSpec.lockedIndices.contains(homeIndex);

      final piece = PieceComponent(
        homeIndex: homeIndex,
        currentSlot: homeIndex,
        position: intro ? puzzleSize / 2 : slotPositions[homeIndex].clone(),
        size: pieceSize,
        clipPath: localPath,
        rows: levelSpec.rows,
        cols: levelSpec.cols,
        isLocked: isLocked,
      );

      if (intro) {
        piece.scale = Vector2.zero();
        piece.add(SequenceEffect([
          ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.35, curve: Curves.easeOutBack, startDelay: homeIndex * stagger)),
          MoveToEffect(slotPositions[homeIndex], EffectController(duration: 0.4, curve: Curves.easeOutCubic)),
        ], onComplete: () {
          AudioService.playNote(_noteFor(homeIndex), volume: 0.25);
          spawnParticles(slotPositions[homeIndex], count: 5);
        }));
      }
      _pieces.add(piece);
      puzzleWorld.add(piece);
    }

    if (intro) {
      // Tap anywhere during the build-up skips to the shuffle.
      puzzleWorld.add(_introSkip = _IntroSkip(size: Vector2(logicalSize, logicalSize + hudSpace)));
      _after(totalPieces * stagger + 0.85, _shuffle);
    } else {
      _shuffle();
    }
  }

  /// Ends the intro build-up early: pieces snap home and the shuffle starts now.
  void skipIntro() {
    if (_shuffleStarted) return;
    for (final piece in _pieces) {
      piece.removeAll(piece.children.whereType<Effect>().toList());
      piece.scale.setAll(1);
      piece.position.setFrom(slotPositions[piece.homeIndex]);
    }
    _shuffle();
  }

  Future<void> _shuffle() async {
    if (_shuffleStarted) return;
    _shuffleStarted = true;
    final round = _round;
    _introSkip?.removeFromParent();
    _introSkip = null;

    final arrivals = <Future<void>>[
      for (final piece in _pieces)
        if (_shuffledMap[piece.homeIndex] != piece.currentSlot)
          piece.slideTo(
            slotPositions[_shuffledMap[piece.homeIndex]!],
            _shuffledMap[piece.homeIndex]!,
            duration: 0.32,
            curve: Curves.easeInOutCubic,
          ),
    ];
    await Future.wait(arrivals);
    if (round != _round || isRemoved) return;

    isShuffling = false;
    if (!reduceMotion) {
      camera.viewfinder.add(MoveEffect.by(Vector2(0, 10), EffectController(duration: 0.1, reverseDuration: 0.1, curve: Curves.bounceIn)));
    }
    Haptics.heavy();
    AudioService.playShuffleThud();
    spawnParticles(puzzleSize / 2, count: 30, radius: 400);
    _updateAudioIntensity();
    if (_tutorial) _showGhost();
  }

  /// Engine-time delay (freezes with the game); dropped if the round changed meanwhile.
  void _after(double seconds, void Function() action) {
    final round = _round;
    add(TimerComponent(
      period: seconds,
      removeOnFinish: true,
      onTick: () {
        if (round == _round) action();
      },
    ));
  }

  /// Slot one step from [slot] toward [direction], or null past the edge.
  int? _slotToward(int slot, SlideDirection direction) {
    var row = slot ~/ levelSpec.cols;
    var col = slot % levelSpec.cols;
    switch (direction) {
      case SlideDirection.up: row--; break;
      case SlideDirection.down: row++; break;
      case SlideDirection.left: col--; break;
      case SlideDirection.right: col++; break;
    }
    if (row < 0 || row >= levelSpec.rows || col < 0 || col >= levelSpec.cols) return null;
    return row * levelSpec.cols + col;
  }

  PieceComponent _pieceAt(int slot) => _pieces.firstWhere((p) => p.currentSlot == slot);

  void onPieceSlide(PieceComponent piece, SlideDirection direction) {
    wake();
    if (isComplete || isFailed || isShuffling) return;
    if (piece.isLocked) {
      _rejectMove(piece, direction);
      return;
    }
    if (_pieces.any((p) => p.isAnimating)) {
      _pendingSlide = (piece, direction);
      return;
    }

    final targetSlot = _slotToward(piece.currentSlot, direction);
    if (targetSlot == null) {
      _rejectMove(piece, direction);
      return;
    }
    final otherPiece = _pieceAt(targetSlot);
    if (otherPiece.isLocked) {
      _rejectMove(piece, direction);
      return;
    }

    final oldSlot = piece.currentSlot;
    final oldPosition = slotPositions[oldSlot].clone();
    final targetPosition = slotPositions[targetSlot].clone();

    final slides = Future.wait([
      piece.slideTo(targetPosition, targetSlot),
      otherPiece.slideTo(oldPosition, oldSlot),
    ]);

    movesUsed++;
    if (_tutorial) {
      _tutorial = false;
      _removeGhost();
    }

    Haptics.light();
    final landedHome = [piece, otherPiece].where((p) => p.currentSlot == p.homeIndex);
    if (landedHome.isEmpty) {
      AudioService.playNote(_noteFor(piece.homeIndex));
    } else {
      for (final p in landedHome) {
        AudioService.playSnap(_noteFor(p.homeIndex));
      }
    }
    spawnParticles(targetPosition, count: 12);

    _updateAudioIntensity();
    _checkCompletion(slides);
    if (!zen && !isComplete && movesUsed >= levelSpec.maxMoves) _onLevelFailed(slides);

    final round = _round;
    slides.then((_) {
      final pending = _pendingSlide;
      _pendingSlide = null;
      if (pending != null && round == _round) onPieceSlide(pending.$1, pending.$2);
    });
  }

  /// Edge, locked piece and locked target all refuse the same way.
  void _rejectMove(PieceComponent piece, SlideDirection direction) {
    Haptics.blocked();
    if (!reduceMotion) piece.nudge(direction);
  }

  void _showGhost() {
    for (final piece in _pieces.where((p) => !p.isLocked)) {
      final target = _slotToward(piece.currentSlot, SlideDirection.right);
      if (target == null || _pieceAt(target).isLocked) continue;
      final from = slotPositions[piece.currentSlot];
      final ghost = CircleComponent(
        radius: 28,
        position: from.clone(),
        anchor: Anchor.center,
        priority: 20,
        paint: Paint()..color = const Color(0xFF00DDDD).withValues(alpha: 0.45),
      );
      if (!reduceMotion) {
        ghost.add(MoveEffect.by(
          slotPositions[target] - from,
          EffectController(duration: 1.2, curve: Curves.easeInOut, infinite: true),
        ));
      }
      puzzleWorld.add(_ghost = ghost);
      footerText.text = _tutorialLabel;
      return;
    }
  }

  void _removeGhost() {
    _ghost?.removeFromParent();
    _ghost = null;
    footerText.text = _footerLabel;
  }

  void debugSolve() {
    wake();
    if (isComplete || isFailed) return;
    final List<Future> arrivals = [];
    for (var piece in _pieces) {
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
    final correctCount = _pieces.where((p) => p.currentSlot == p.homeIndex).length;
    final progress = correctCount / _pieces.length;
    AudioService.updateAmbientIntensity(progress);
  }

  void spawnParticles(Vector2 position, {int count = 10, double radius = 50}) {
    if (reduceMotion) return;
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

  /// Skips the build-up: the solved board reshuffles straight away.
  void retry() {
    resumeEngine();
    overlays.remove('Solved');
    overlays.remove('Failed');
    _setupPuzzle(intro: false);
  }

  /// Allowed during the intro shuffle too; hints are not refilled by [retry].
  void triggerHint() {
    wake(); // may come from a screen reader action, not a touch
    if (isComplete || isFailed || showHints || hintsRemaining <= 0) return;
    showHints = true;
    hintsRemaining--;
    Haptics.medium();
    add(TimerComponent(period: 3, removeOnFinish: true, onTick: () => showHints = false));
  }

  /// Seconds without input before an unchanging board stops drawing frames.
  static const idleAfter = 4.0;
  double _idle = 0;
  bool _idlePaused = false;

  /// Input arrived: restart the idle clock and draw again if only idling stopped the engine.
  void wake() {
    _idle = 0;
    if (_idlePaused) resumeEngine();
  }

  // Any other pause (menu, result card, covering route) owns the engine; wake() leaves it alone.
  @override
  void pauseEngine() {
    _idlePaused = false;
    super.pauseEngine();
  }

  @override
  void resumeEngine() {
    _idlePaused = false;
    _idle = 0;
    super.resumeEngine();
  }

  /// Something still animates on its own: a slide, shake, particles, a pending delay.
  bool get _busy => showHints || hintAlpha > 0 ||
      descendants().any((c) => c is Effect || c is TimerComponent || c is ParticleSystemComponent);

  @override
  void update(double dt) {
    super.update(dt);
    hintAlpha = (hintAlpha + (showHints ? dt / 0.15 : -dt / 0.3)).clamp(0.0, 1.0);
    if (!_frozen && !reduceMotion) {
      background.update(dt);
      dvdBlock.update(dt);
    }
    // Redrawing an idle board costs most of a CPU core; the drift pauses until the next touch.
    _idle += dt;
    if (_idle >= idleAfter && !_busy) {
      super.pauseEngine();
      _idlePaused = true;
    }
  }

  void _checkCompletion([Future<void>? slides]) {
    if (_pieces.every((p) => p.currentSlot == p.homeIndex)) _onPuzzleComplete(slides ?? Future.value());
  }

  void _showResult(String overlay) {
    _frozen = true;
    overlays.add(overlay);
    // Nothing moves behind the card once the last particles land: stop producing frames.
    _after(0.8, _pauseWhenIdle);
  }

  void _pauseWhenIdle() {
    if (showHints || hintAlpha > 0) return _after(0.5, _pauseWhenIdle);
    pauseEngine();
  }

  /// Progress is saved at once; the overlay waits for the last slide and the celebration.
  Future<void> _onPuzzleComplete(Future<void> slides) async {
    if (isComplete) return;
    isComplete = true;
    _pendingSlide = null;
    final round = _round;

    if (!zen) {
      int stars = 1;
      if (movesUsed <= levelSpec.maxMoves * 0.5) {
        stars = 3;
      } else if (movesUsed <= levelSpec.maxMoves * 0.8) {
        stars = 2;
      }
      buildContext!.read<AppState>().completeLevel(levelNumber, movesUsed, stars);
    }

    await slides;
    if (round != _round || isRemoved) return;

    Haptics.solved();
    AudioService.playResolve(_minorKey ? 0 : 1);
    spawnParticles(puzzleSize / 2, count: 50, radius: 600);
    if (!reduceMotion) {
      for (final piece in _pieces) {
        piece.add(ScaleEffect.to(
          Vector2.all(1.08),
          EffectController(duration: 0.18, curve: Curves.easeOutBack, alternate: true, startDelay: piece.homeIndex * 0.03),
        ));
      }
    }
    final wave = reduceMotion ? 0.0 : _pieces.length * 0.03 + 0.36;
    _after(max(0.7, wave), () => _showResult('Solved'));
  }

  Future<void> _onLevelFailed(Future<void> slides) async {
    if (isFailed || isComplete) return;
    isFailed = true;
    _pendingSlide = null;
    final round = _round;

    await slides;
    if (round != _round || isRemoved) return;

    AudioService.playFail();
    Haptics.medium();
    if (!reduceMotion) {
      for (final piece in _pieces) {
        piece.add(MoveEffect.by(Vector2(12, 0), EffectController(duration: 0.04, alternate: true, repeatCount: 3)));
      }
    }
    _after(0.5, () => _showResult('Failed'));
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

/// Covers the board during the intro build-up; a tap skips straight to the shuffle.
/// Drag (not tap) callbacks: TapCallbacks would leave a MultiTapDispatcher on
/// the game after removal, delaying every later piece drag in the gesture arena.
/// The drag recognizer fires onDragStart on touch down, so a tap still skips.
class _IntroSkip extends PositionComponent with DragCallbacks, HasGameReference<SquigGame> {
  _IntroSkip({super.size}) : super(priority: 100);

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    game.skipIntro();
  }
}
