import 'package:squig/domain/models/puzzle_spec.dart';

abstract class PuzzleRepository {
  Future<List<PuzzleSpec>> getPuzzles();
  Future<PuzzleSpec?> getPuzzleById(String id);
  Future<void> savePuzzle(PuzzleSpec puzzle);
  Future<void> deletePuzzle(String id);
}

class InMemoryPuzzleRepository implements PuzzleRepository {
  final List<PuzzleSpec> _puzzles = [];

  @override
  Future<List<PuzzleSpec>> getPuzzles() async {
    return List.unmodifiable(_puzzles);
  }

  @override
  Future<PuzzleSpec?> getPuzzleById(String id) async {
    try {
      return _puzzles.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> savePuzzle(PuzzleSpec puzzle) async {
    final index = _puzzles.indexWhere((p) => p.id == puzzle.id);
    if (index >= 0) {
      _puzzles[index] = puzzle;
    } else {
      _puzzles.add(puzzle);
    }
  }

  @override
  Future<void> deletePuzzle(String id) async {
    _puzzles.removeWhere((p) => p.id == id);
  }
}
