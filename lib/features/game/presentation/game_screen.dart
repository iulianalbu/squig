import 'package:flutter/material.dart' hide Image;
import 'package:flame/game.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:squig/core/presentation/squig_shell.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

class GameScreen extends StatefulWidget {
  final String puzzleId;

  const GameScreen({super.key, required this.puzzleId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SquigGame _game;

  @override
  void initState() {
    super.initState();
    _game = SquigGame(puzzleId: widget.puzzleId);
  }

  Widget _buildMenuOverlay(BuildContext context, String title, Color titleColor, {bool isSuccess = false}) {
    final currentLevel = int.tryParse(widget.puzzleId) ?? 1;
    final nextLevel = currentLevel + 1;
    final hasNextLevel = nextLevel <= 30;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        width: 300,
        decoration: BoxDecoration(
          color: const Color(0xFF0D1515).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: titleColor.withValues(alpha: 0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 40,
              offset: const Offset(0, 20),
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: GoogleFonts.jetBrainsMono(
                color: titleColor, 
                fontSize: 28, 
                fontWeight: FontWeight.w900, 
                letterSpacing: 6,
                shadows: [
                  Shadow(color: titleColor.withValues(alpha: 0.5), blurRadius: 15)
                ],
              ),
            ),
            const SizedBox(height: 40),
            if (isSuccess && hasNextLevel)
              _buildOverlayButton(
                label: 'NEXT LEVEL', 
                color: titleColor, 
                onPressed: () => context.pushReplacement('/game/$nextLevel')
              ),
            const SizedBox(height: 16),
            _buildOverlayButton(
              label: 'RETRY', 
              color: Colors.white, 
              isOutline: true,
              onPressed: () {
                _game.retry();
                setState(() {});
              }
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/'),
              child: Text(
                'QUIT TO MENU', 
                style: GoogleFonts.jetBrainsMono(color: Colors.white24, fontSize: 11, letterSpacing: 2),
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
    bool isOutline = false
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isOutline ? Colors.transparent : color,
        foregroundColor: isOutline ? Colors.white : Colors.black,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isOutline ? const BorderSide(color: Colors.white10) : BorderSide.none,
        ),
        elevation: isOutline ? 0 : 10,
        shadowColor: color.withValues(alpha: 0.5),
      ),
      child: Text(
        label, 
        style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 2)
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SquigShell(
      currentIndex: 1,
      subTitle: 'Chapter I',
      title: 'Level ${widget.puzzleId.padLeft(2, '0')}',
      actions: [
        IconButton(
          onPressed: () => _game.debugSolve(),
          icon: const Icon(Icons.bug_report, color: Colors.orangeAccent, size: 22),
        ),
        IconButton(
          onPressed: () {
            _game.triggerHint();
            setState(() {}); 
          },
          icon: const Icon(Icons.lightbulb, color: Color(0xFF00DDDD), size: 22),
        ),
      ],
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 100, bottom: 100),
          child: AspectRatio(
            aspectRatio: SquigGame.logicalSize / (SquigGame.logicalSize + SquigGame.hudSpace),
            child: GameWidget(
              game: _game,
              overlayBuilderMap: {
                'Solved': (context, game) => _buildMenuOverlay(context, 'SOLVED', const Color(0xFF00FFCC), isSuccess: true),
                'Failed': (context, game) => _buildMenuOverlay(context, 'FAILED', Colors.redAccent),
              },
            ),
          ),
        ),
      ),
    );
  }
}
