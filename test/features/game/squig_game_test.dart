import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SquigGame Logic', () {
    testWithGame<SquigGame>(
      'Level 1 spawns one piece per 3x3 slot',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        final pieces = game.puzzleWorld.children.query<PieceComponent>();
        expect(pieces.length, 9);
        expect(pieces.map((p) => p.homeIndex).toSet().length, 9);
      },
    );
  });

  group('Hints', () {
    testWithGame<SquigGame>(
      'work during the intro shuffle, cap at 3, and retry does not refill',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        expect(game.isShuffling, isTrue);
        game.triggerHint();
        expect(game.showHints, isTrue);
        expect(game.hintsRemaining, 2);

        game.triggerHint(); // ignored while a hint is showing
        expect(game.hintsRemaining, 2);

        for (var i = 0; i < 3; i++) {
          game.showHints = false;
          game.triggerHint();
        }
        expect(game.hintsRemaining, 0);
        expect(game.showHints, isFalse);

        game.retry();
        expect(game.hintsRemaining, 0);
      },
    );
  });

  group('Zen', () {
    testWithGame<SquigGame>(
      'never fails past the normal move limit',
      () => SquigGame(puzzleId: '1', zen: true),
      (game) async {
        game.isShuffling = false;
        PieceComponent at(int slot) => game.puzzleWorld.children
            .query<PieceComponent>()
            .firstWhere((p) => p.currentSlot == slot);

        // Pieces start home (the shuffle is deferred), so keep 0/1 swapped
        // and toggle 3/4 to rack up moves without ever solving.
        game.onPieceSlide(at(0), SlideDirection.right);
        game.update(1);
        final limit = game.levelSpec.maxMoves;
        for (var i = 0; i < limit + 1; i++) {
          game.onPieceSlide(at(3), SlideDirection.right);
          game.update(1);
        }
        expect(game.movesUsed, greaterThan(limit));
        expect(game.isFailed, isFalse);
        expect(game.overlays.isActive('Failed'), isFalse);
      },
    );
  });
}
