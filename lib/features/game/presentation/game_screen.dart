import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

class GameScreen extends StatelessWidget {
  final String puzzleId;

  const GameScreen({super.key, required this.puzzleId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Puzzle: $puzzleId'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GameWidget(
        game: SquigGame(puzzleId: puzzleId),
      ),
    );
  }
}
