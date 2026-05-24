import 'package:flutter_test/flutter_test.dart';
import 'package:flame_test/flame_test.dart';
import 'package:squig/features/game/presentation/squig_game.dart';
import 'package:squig/features/game/presentation/piece_component.dart';

void main() {
  group('SquigGame Logic', () {
    testWithGame<SquigGame>(
      'Pieces are added and scattered',
      () => SquigGame(puzzleId: 'test'),
      (game) async {
        await game.ready();
        final pieces = game.children.query<PieceComponent>();
        expect(pieces.length, equals(9));
        
        for (final piece in pieces) {
          expect(piece.currentSlot, isNotNull);
        }
      },
    );

    // Note: Testing drag and snap usually requires more complex simulation
    // but we can at least check if the components exist.
  });
}
