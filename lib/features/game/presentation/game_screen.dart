import 'package:flutter/material.dart';

class GameScreen extends StatelessWidget {
  final String puzzleId;

  const GameScreen({super.key, required this.puzzleId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Puzzle: $puzzleId')),
      body: const Center(
        child: Text('Flame Game will be here'),
      ),
    );
  }
}
