import 'package:flutter/material.dart' hide Image;
import 'package:flame/game.dart';
import 'package:go_router/go_router.dart';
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
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: titleColor.withValues(alpha: 0.5), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(color: titleColor, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4),
            ),
            const SizedBox(height: 32),
            if (isSuccess && hasNextLevel)
              ElevatedButton(
                onPressed: () {
                  context.pushReplacement('/game/$nextLevel');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: titleColor,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(200, 60),
                ),
                child: const Text('NEXT LEVEL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            if (!isSuccess || !hasNextLevel)
              ElevatedButton(
                onPressed: () {
                  _game.retry();
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSuccess ? Colors.white24 : titleColor,
                  foregroundColor: isSuccess ? Colors.white : Colors.black,
                  minimumSize: const Size(160, 50),
                ),
                child: const Text('RETRY', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('QUIT TO MENU', style: TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => context.go('/'),
                  ),
                  const Spacer(),
                  Text(
                    'LEVEL ${widget.puzzleId}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      _game.triggerHint();
                      setState(() {}); 
                    },
                    icon: const Icon(Icons.lightbulb, color: Colors.cyanAccent, size: 20),
                    label: Text(
                      'HINT (${_game.hintsRemaining})',
                      style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            // CENTERED GAME AREA
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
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
            ),

            // FOOTER
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'SLIDE ADJACENT PIECES TO MATCH PATTERN',
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
