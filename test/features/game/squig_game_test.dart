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
}
