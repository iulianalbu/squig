import 'package:flutter_test/flutter_test.dart';
import 'package:squig/domain/models/puzzle_spec.dart';
import 'package:squig/domain/models/piece_spec.dart';
import 'package:squig/domain/models/block_mask_spec.dart';

void main() {
  group('PuzzleSpec Models', () {
    test('PieceSpec equality', () {
      const p1 = PieceSpec(index: 0, homeRow: 0, homeCol: 0);
      const p2 = PieceSpec(index: 0, homeRow: 0, homeCol: 0);
      expect(p1, equals(p2));
    });

    test('PuzzleSpec creation', () {
      const puzzle = PuzzleSpec(
        id: 'test',
        seed: 'seed',
        width: 100,
        height: 100,
        source: PuzzleSource(type: PuzzleSourceType.procedural),
        seamPaths: [],
        blockMask: BlockMaskSpec(width: 50, height: 50),
        pieces: [
          PieceSpec(index: 0, homeRow: 0, homeCol: 0),
        ],
      );
      expect(puzzle.id, 'test');
      expect(puzzle.pieces.length, 1);
    });
  });
}
