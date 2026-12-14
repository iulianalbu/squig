import 'package:flame_test/flame_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

Iterable<PieceComponent> _pieces(SquigGame game) =>
    game.puzzleWorld.children.query<PieceComponent>();

PieceComponent _at(SquigGame game, int slot) =>
    _pieces(game).firstWhere((p) => p.currentSlot == slot);

/// Advances engine time in small steps, letting slide futures resolve between frames.
Future<void> _tick(SquigGame game, double seconds) async {
  for (var t = 0.0; t < seconds; t += 0.05) {
    game.update(0.05);
    await Future<void>.delayed(Duration.zero);
  }
}

/// Skips the intro and lets the shuffle land.
Future<void> _shuffled(SquigGame game) async {
  game.skipIntro();
  await _tick(game, 0.5);
}

/// Puts every piece home in the model (positions are irrelevant to the logic).
void _allHome(SquigGame game) {
  for (final p in _pieces(game)) {
    p.currentSlot = p.homeIndex;
  }
}

void _registerOverlays(SquigGame game) {
  for (final name in ['Solved', 'Failed']) {
    game.overlays.addEntry(name, (_, _) => const SizedBox());
  }
}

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

  group('Intro', () {
    testWithGame<SquigGame>(
      'runs on engine time and shuffles within about 1.6s',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        await _tick(game, 1.0);
        expect(game.isShuffling, isTrue);
        await _tick(game, 0.7);
        expect(game.isShuffling, isFalse);
      },
    );

    testWithGame<SquigGame>(
      'skipIntro jumps straight to the shuffle',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        await _shuffled(game);
        expect(game.isShuffling, isFalse);
        expect(_pieces(game).every((p) => p.scale.x == 1), isTrue);
      },
    );

    testWithGame<SquigGame>(
      'retry skips the build-up and only shuffles',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        await _shuffled(game);
        game.retry();
        await _tick(game, 0.5);
        expect(game.isShuffling, isFalse);
        expect(_pieces(game).length, 9);
        expect(_pieces(game).every((p) => p.scale.x == 1), isTrue);
      },
    );
  });

  group('Swaps', () {
    testWithGame<SquigGame>(
      'a swipe during a slide is replayed once the slide lands',
      () => SquigGame(puzzleId: '1', zen: true),
      (game) async {
        await _shuffled(game);
        _allHome(game);
        game.onPieceSlide(_at(game, 0), SlideDirection.right);
        game.onPieceSlide(_at(game, 3), SlideDirection.right);
        expect(game.movesUsed, 1);
        await _tick(game, 0.6);
        expect(game.movesUsed, 2);
        expect(_at(game, 3).homeIndex, 4);
      },
    );

    testWithGame<SquigGame>(
      'a move off the edge costs nothing',
      () => SquigGame(puzzleId: '1', zen: true),
      (game) async {
        await _shuffled(game);
        _allHome(game);
        game.onPieceSlide(_at(game, 0), SlideDirection.left);
        game.onPieceSlide(_at(game, 0), SlideDirection.up);
        expect(game.movesUsed, 0);
        expect(_pieces(game).any((p) => p.isAnimating), isFalse);
      },
    );
  });

  group('Result sequence', () {
    testWithGame<SquigGame>(
      'Solved overlay waits for the slide and the celebration',
      () => SquigGame(puzzleId: '1', zen: true),
      (game) async {
        _registerOverlays(game);
        await _shuffled(game);
        _allHome(game);
        _pieces(game).firstWhere((p) => p.homeIndex == 0).currentSlot = 1;
        _pieces(game).firstWhere((p) => p.homeIndex == 1).currentSlot = 0;

        game.onPieceSlide(_at(game, 0), SlideDirection.right);
        expect(game.isComplete, isTrue);
        expect(game.overlays.isActive('Solved'), isFalse);
        await _tick(game, 0.6);
        expect(game.overlays.isActive('Solved'), isFalse);
        await _tick(game, 0.6);
        expect(game.overlays.isActive('Solved'), isTrue);
      },
    );

    testWithGame<SquigGame>(
      'Failed overlay follows the last slide and the shake',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        _registerOverlays(game);
        await _shuffled(game);
        _allHome(game);
        game.movesUsed = game.levelSpec.maxMoves - 1;

        game.onPieceSlide(_at(game, 0), SlideDirection.right);
        expect(game.isFailed, isTrue);
        expect(game.overlays.isActive('Failed'), isFalse);
        await _tick(game, 1.0);
        expect(game.overlays.isActive('Failed'), isTrue);
      },
    );
    testWithGame<SquigGame>(
      'engine pauses once the result has settled; retry resumes it',
      () => SquigGame(puzzleId: '1', zen: true),
      (game) async {
        _registerOverlays(game);
        await _shuffled(game);
        _allHome(game);
        _pieces(game).firstWhere((p) => p.homeIndex == 0).currentSlot = 1;
        _pieces(game).firstWhere((p) => p.homeIndex == 1).currentSlot = 0;

        game.onPieceSlide(_at(game, 0), SlideDirection.right);
        await _tick(game, 1.2);
        expect(game.overlays.isActive('Solved'), isTrue);
        expect(game.paused, isFalse);
        await _tick(game, 1.0);
        expect(game.paused, isTrue);

        game.retry();
        expect(game.paused, isFalse);
        expect(game.overlays.isActive('Solved'), isFalse);
      },
    );
  });

  group('Idle pause', () {
    testWithGame<SquigGame>(
      'an untouched board stops drawing; a touch wakes it',
      () => SquigGame(puzzleId: '2'),
      (game) async {
        await _shuffled(game);
        await _tick(game, SquigGame.idleAfter - 1);
        expect(game.paused, isFalse);
        await _tick(game, 1.5);
        expect(game.paused, isTrue);
        game.wake();
        expect(game.paused, isFalse);
      },
    );
    testWithGame<SquigGame>(
      'a hint keeps it awake while it shows',
      () => SquigGame(puzzleId: '2'),
      (game) async {
        await _shuffled(game);
        await _tick(game, SquigGame.idleAfter - 1);
        game.triggerHint();
        await _tick(game, 2.5);
        expect(game.paused, isFalse);
      },
    );
    testWithGame<SquigGame>(
      'a touch does not undo a pause someone else made',
      () => SquigGame(puzzleId: '2'),
      (game) async {
        await _shuffled(game);
        game.pauseEngine(); // pause menu, result card or covering route
        game.wake();
        expect(game.paused, isTrue);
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

    testWithGame<SquigGame>(
      'fade in, hold 3s on engine time, fade out',
      () => SquigGame(puzzleId: '1'),
      (game) async {
        game.triggerHint();
        expect(game.hintAlpha, 0);
        await _tick(game, 0.2);
        expect(game.hintAlpha, 1);
        await _tick(game, 3.0);
        expect(game.showHints, isFalse);
        await _tick(game, 0.4);
        expect(game.hintAlpha, 0);
      },
    );
  });

  group('Zen', () {
    testWithGame<SquigGame>(
      'never fails past the normal move limit',
      () => SquigGame(puzzleId: '1', zen: true),
      (game) async {
        await _shuffled(game);
        _allHome(game);

        // Keep 0/1 swapped and toggle 3/4 to rack up moves without ever solving.
        game.onPieceSlide(_at(game, 0), SlideDirection.right);
        await _tick(game, 0.3);
        final limit = game.levelSpec.maxMoves;
        for (var i = 0; i < limit + 1; i++) {
          game.onPieceSlide(_at(game, 3), SlideDirection.right);
          await _tick(game, 0.3);
        }
        expect(game.movesUsed, greaterThan(limit));
        expect(game.isFailed, isFalse);
        expect(game.overlays.isActive('Failed'), isFalse);
      },
    );
  });
}
