import 'package:flutter/material.dart' hide Image;
import 'package:flame/game.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

class GameScreen extends StatelessWidget {
  final String puzzleId;

  const GameScreen({super.key, required this.puzzleId});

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
                    puzzleId.toUpperCase().replaceAll('_', ' '),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48), // Balancing spacer for the back button
                ],
              ),
            ),

            // CENTERED GAME AREA
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: AspectRatio(
                    aspectRatio: 1.0, // Force a perfect square
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white10, width: 1),
                          ),
                          child: GameWidget(
                            game: SquigGame(puzzleId: puzzleId),
                          ),
                        );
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
