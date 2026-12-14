import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import 'package:flutter/semantics.dart';
import 'package:flame/game.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:squig/core/presentation/squig_shell.dart';
import 'package:squig/core/utils/haptics.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/domain/models/level_glyph.dart';
import 'package:squig/domain/models/phase.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

class GameScreen extends StatefulWidget {
  final String puzzleId;

  /// Zen mode ignores [puzzleId] and plays random levels endlessly.
  final bool zen;

  const GameScreen({super.key, this.puzzleId = '1', this.zen = false});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SquigGame _game;
  late final AppLifecycleListener _lifecycle;

  /// We paused the engine because another route covered the game.
  bool _offstagePaused = false;

  @override
  void initState() {
    super.initState();
    _game = _newGame();
    // Inactive precedes hidden and also covers incoming calls.
    _lifecycle = AppLifecycleListener(onInactive: _pause);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Flame's GameLoop ticker ignores TickerMode, so a covering route would leave it running.
    final onstage = TickerMode.valuesOf(context).enabled;
    if (!onstage && !_game.paused) {
      _game.pauseEngine();
      _offstagePaused = true;
    } else if (onstage && _offstagePaused) {
      _offstagePaused = false;
      if (!_paused) _game.resumeEngine(); // a result card re-pauses itself
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  bool get _paused => _game.overlays.isActive('Paused');

  bool get _resultShown =>
      _game.overlays.isActive('Solved') || _game.overlays.isActive('Failed');

  void _pause() {
    // isComplete covers the gap before the delayed Solved overlay appears.
    if (_paused || _resultShown || _game.isComplete || _game.isFailed) return;
    _game.pauseEngine();
    _game.overlays.add('Paused');
    setState(() {});
  }

  void _resume() {
    _game.overlays.remove('Paused');
    _game.resumeEngine();
    setState(() {});
  }

  SquigGame _newGame() => widget.zen
      ? SquigGame(puzzleId: '${Random().nextInt(60) + 1}', zen: true)
      : SquigGame(puzzleId: widget.puzzleId);

  Widget _buildMenuOverlay(
    BuildContext context,
    String title,
    Color titleColor, {
    bool isSuccess = false,
    bool paused = false,
  }) {
    final nextLevel = _game.levelNumber + 1;
    final moves = widget.zen
        ? 'MOVES ${_game.movesUsed}'
        : 'MOVES ${_game.movesUsed} / ${_game.levelSpec.maxMoves}';
    final stars = isSuccess && !widget.zen
        ? context.watch<AppState>().getResult(_game.levelNumber)?.stars ?? 0
        : 0;

    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0,
        end: 1,
      ),
      duration: const Duration(milliseconds: 300),
      // Scrim fades in over the first 200ms; card scales 0.9 -> 1 with easeOutBack.
      builder: (context, t, card) => ColoredBox(
        color: Colors.black.withValues(alpha: 0.54 * min(1, t * 1.5)),
        child: Opacity(
          opacity: t,
          child: Transform.scale(
            scale: 0.9 + 0.1 * Curves.easeOutBack.transform(t),
            child: card,
          ),
        ),
      ),
      child: Center(
        // Scrolls instead of overflowing when the board area is short.
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(32),
            width: 300,
            decoration: BoxDecoration(
              color: const Color(0xFF0D1515).withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: titleColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // FittedBox keeps 'HARMONIZED' on one line.
                FittedBox(
                  child: Text(
                    title,
                    style: GoogleFonts.jetBrainsMono(
                      color: titleColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      shadows: [
                        Shadow(
                          color: titleColor.withValues(alpha: 0.5),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  ),
                ),
                if (!paused) ...[
                  const SizedBox(height: 16),
                  _ResultStats(
                    moves: moves,
                    stars: stars,
                    color: titleColor,
                    announcement: isSuccess ? 'Level solved' : 'Out of moves',
                  ),
                ],
                const SizedBox(height: 40),
                if (paused) ...[
                  _buildOverlayButton(
                    label: 'RESUME',
                    color: titleColor,
                    onPressed: _resume,
                  ),
                  const SizedBox(height: 16),
                  _buildOverlayButton(
                    label: 'RESTART',
                    color: Colors.white,
                    isOutline: true,
                    onPressed: () {
                      _resume();
                      _game.retry();
                    },
                  ),
                ] else if (widget.zen)
                  _buildOverlayButton(
                    label: 'NEXT',
                    color: titleColor,
                    onPressed: () => setState(() => _game = _newGame()),
                  )
                else ...[
                  if (isSuccess) ...[
                    _buildOverlayButton(
                      label: 'NEXT LEVEL',
                      color: titleColor,
                      onPressed: () =>
                          context.pushReplacement('/game/$nextLevel'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildOverlayButton(
                    label: 'RETRY',
                    color: Colors.white,
                    isOutline: true,
                    onPressed: () {
                      _game.retry();
                      setState(() {});
                    },
                  ),
                ],
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/'),
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: Text(
                    paused ? 'LEVELS' : 'QUIT TO MENU',
                    style: GoogleFonts.jetBrainsMono(
                      color: Colors.white60,
                      fontSize: 11,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlayButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isOutline = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isOutline ? Colors.transparent : color,
        foregroundColor: isOutline ? Colors.white : Colors.black,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isOutline
              ? const BorderSide(color: Colors.white10)
              : BorderSide.none,
        ),
        elevation: isOutline ? 0 : 10,
        shadowColor: color.withValues(alpha: 0.5),
      ),
      child: Text(
        label,
        style: GoogleFonts.jetBrainsMono(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildLevelInfo() {
    final spec = _game.levelSpec;
    final phase = Phase.ofLevel(_game.levelNumber);
    final caption = [
      if (widget.zen) 'ZEN' else ...[phase.label, phase.name],
      '${spec.rows}×${spec.cols}',
      if (spec.isBossLevel) 'BOSS',
    ].join(' · ').toUpperCase();
    return Column(
      children: [
        Text(
          LevelGlyph.forLevel(_game.levelNumber).title,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.0,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            caption,
            maxLines: 1,
            style: GoogleFonts.jetBrainsMono(
              color: const Color(0xFF00DDDD).withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 4,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hints = _game.hintsRemaining;
    return PopScope(
      canPop: false,
      // First back pauses; back from any menu card leaves to the level list.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // canPop:false also blocks the drawer's local history entry: close it first.
        if (ModalRoute.of(context)?.willHandlePopInternally ?? false) {
          Navigator.of(context).pop();
          return;
        }
        if (_paused || _resultShown) {
          context.go('/');
        } else {
          _pause();
        }
      },
      // Any touch on the screen wakes an idle-paused board before the touch is handled.
      child: Listener(
        onPointerDown: (_) => _game.wake(),
        onPointerMove: (_) => _game.wake(),
        child: SquigShell(
          currentIndex: widget.zen ? 2 : 1,
          title: widget.zen
              ? 'Zen'
              : 'Level ${widget.puzzleId.padLeft(2, '0')}',
          actions: [
            IconButton(
              tooltip: 'Pause',
              onPressed: _pause,
              icon: const Icon(Icons.pause, color: Color(0xFF00DDDD), size: 22),
            ),
            if (kDebugMode)
              IconButton(
                onPressed: () => _game.debugSolve(),
                icon: const Icon(
                  Icons.bug_report,
                  color: Colors.orangeAccent,
                  size: 22,
                ),
              ),
            if (context.watch<AppState>().setting(Setting.showHints))
              Opacity(
                opacity: hints > 0 ? 1.0 : 0.3,
                child: Badge(
                  label: Text(
                    '$hints',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  backgroundColor: const Color(0xFF00DDDD),
                  textColor: Colors.black,
                  offset: const Offset(-4, 4),
                  child: IconButton(
                    tooltip: '$hints hints left',
                    onPressed: hints > 0 && !_paused
                        ? () {
                            _game.triggerHint();
                            setState(() {});
                          }
                        : null,
                    icon: const Icon(
                      Icons.lightbulb,
                      color: Color(0xFF00DDDD),
                      size: 22,
                    ),
                  ),
                ),
              ),
          ],
          // Body extends behind the header and nav; clear both with a little air.
          child: Padding(
            padding: EdgeInsets.only(
              top: SquigShell.headerHeight(context) + 16,
              bottom: SquigShell.navHeight(context) + 8,
            ),
            child: Column(
              children: [
                _buildLevelInfo(),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio:
                          SquigGame.logicalSize /
                          (SquigGame.logicalSize + SquigGame.hudSpace),
                      child: GameWidget(
                        game: _game,
                        overlayBuilderMap: {
                          'Solved': (context, game) => _buildMenuOverlay(
                            context,
                            widget.zen ? 'HARMONIZED' : 'SOLVED',
                            const Color(0xFF00FFCC),
                            isSuccess: true,
                          ),
                          'Failed': (context, game) => _buildMenuOverlay(
                            context,
                            'FAILED',
                            Colors.redAccent,
                          ),
                          'Paused': (context, game) => _buildMenuOverlay(
                            context,
                            'PAUSED',
                            const Color(0xFF00DDDD),
                            paused: true,
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves used and best stars on a result card; stars tick in one at a time.
class _ResultStats extends StatefulWidget {
  final String moves;
  final int stars;
  final Color color;
  final String announcement;

  const _ResultStats({
    required this.moves,
    required this.stars,
    required this.color,
    required this.announcement,
  });

  @override
  State<_ResultStats> createState() => _ResultStatsState();
}

class _ResultStatsState extends State<_ResultStats> {
  int _shown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.announcement,
        Directionality.of(context),
      );
      if (widget.stars == 0 || MediaQuery.disableAnimationsOf(context)) return;
      _timer = Timer.periodic(const Duration(milliseconds: 120), (t) {
        Haptics.light();
        setState(() => _shown++);
        if (_shown >= widget.stars) t.cancel();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = MediaQuery.disableAnimationsOf(context)
        ? widget.stars
        : _shown;
    return Column(
      children: [
        Text(
          widget.moves,
          style: GoogleFonts.jetBrainsMono(
            color: Colors.white60,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
        ),
        if (widget.stars > 0) ...[
          const SizedBox(height: 12),
          Semantics(
            label: 'Best: ${widget.stars} of 3 stars',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < shown ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i < shown ? widget.color : Colors.white24,
                    size: 28,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
