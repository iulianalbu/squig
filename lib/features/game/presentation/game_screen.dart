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
      body: Stack(
        children: [
          // Use fill to ensure GameWidget takes the whole screen
          Positioned.fill(
            child: GameWidget(
              game: SquigGame(puzzleId: puzzleId),
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
