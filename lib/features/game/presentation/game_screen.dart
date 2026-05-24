import 'package:flutter/material.dart' hide Image;
import 'package:flame/game.dart';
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
                    onPressed: () => Navigator.of(context).pop(),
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
                      setState(() {}); // Rebuild to update hints remaining if shown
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
