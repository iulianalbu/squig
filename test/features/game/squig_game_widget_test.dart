import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

void main() {
  late AppState appState;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    appState = AppState(await SharedPreferences.getInstance());
  });

  Future<void> pumpGame(WidgetTester tester, SquigGame game, {bool reduceMotion = false}) =>
      tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
              child: child!,
            ),
            home: GameWidget(game: game),
          ),
        ),
      );

  testWidgets('first run on level 1 teaches drag-to-swap until the first swap', (tester) async {
    final game = SquigGame(puzzleId: '1');
    await pumpGame(tester, game);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(game.isShuffling, isFalse);
    expect(game.puzzleWorld.children.query<CircleComponent>(), hasLength(1));
    expect(game.footerText.text, contains('DRAG A TILE'));

    final pieces = game.puzzleWorld.children.query<PieceComponent>();
    final piece = pieces.firstWhere((p) =>
        !p.isLocked &&
        p.currentSlot % game.levelSpec.cols < game.levelSpec.cols - 1 &&
        !pieces.firstWhere((o) => o.currentSlot == p.currentSlot + 1).isLocked);
    game.onPieceSlide(piece, SlideDirection.right);
    await tester.pump(const Duration(milliseconds: 100));

    expect(game.puzzleWorld.children.query<CircleComponent>(), isEmpty);
    expect(game.footerText.text, 'HARMONIZE THE TOPOLOGY');
  });

  testWidgets('reduce motion: no scale-in, particles or moving background', (tester) async {
    final game = SquigGame(puzzleId: '2');
    await pumpGame(tester, game, reduceMotion: true);
    await tester.pump(const Duration(milliseconds: 100));

    expect(game.reduceMotion, isTrue);
    expect(game.puzzleWorld.children.query<PieceComponent>().every((p) => p.scale.x == 1), isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(game.isShuffling, isFalse);
    expect(game.puzzleWorld.children.query<ParticleSystemComponent>(), isEmpty);
    expect(game.puzzleWorld.children.query<CircleComponent>(), isEmpty); // not level 1
  });
}
