import 'dart:math';
import 'package:flutter/material.dart' hide Image;
import 'package:flame/game.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:squig/core/presentation/squig_shell.dart';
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

  @override
  void initState() {
    super.initState();
    _game = _newGame();
  }

  SquigGame _newGame() => widget.zen
      ? SquigGame(puzzleId: '${Random().nextInt(60) + 1}', zen: true)
      : SquigGame(puzzleId: widget.puzzleId);

  Widget _buildMenuOverlay(
    BuildContext context,
    String title,
    Color titleColor, {
    bool isSuccess = false,
  }) {
    final nextLevel = _game.levelNumber + 1;

    return Center(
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
            const SizedBox(height: 40),
            if (widget.zen)
              _buildOverlayButton(
                label: 'NEXT',
                color: titleColor,
                onPressed: () => setState(() => _game = _newGame()),
              )
            else ...[
              if (isSuccess)
                _buildOverlayButton(
                  label: 'NEXT LEVEL',
                  color: titleColor,
                  onPressed: () => context.pushReplacement('/game/$nextLevel'),
                ),
              const SizedBox(height: 16),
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
              child: Text(
                'QUIT TO MENU',
                style: GoogleFonts.jetBrainsMono(
                  color: Colors.white24,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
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
    return SquigShell(
      currentIndex: widget.zen ? 2 : 1,
      title: widget.zen ? 'Zen' : 'Level ${widget.puzzleId.padLeft(2, '0')}',
      actions: [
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
                onPressed: hints > 0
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
      // Header is 110 tall, bottom nav 90 (body extends behind both).
      child: Padding(
        padding: const EdgeInsets.only(top: 134, bottom: 100),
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
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
