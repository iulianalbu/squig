import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/game/presentation/game_screen.dart';
import 'package:squig/features/game/presentation/squig_game.dart';

void main() {
  group('GameScreen Header Tests', () {
    late AppState appState;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      appState = AppState(prefs);
    });

    testWidgets('Header displays level number', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(home: GameScreen(puzzleId: '1')),
        ),
      );

      // Allow initial game timers to fire without waiting for infinite animations
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Level 01'), findsOneWidget);
    });

    testWidgets('Hint tap keeps the running game mounted', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(home: GameScreen(puzzleId: '16')),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      final gameState = tester.state(
        find.byWidgetPredicate((w) => w is GameWidget),
      );

      await tester.tap(find.byIcon(Icons.lightbulb));
      await tester.pump(const Duration(milliseconds: 100));

      // Rebuild must not remount the GameWidget (that disposed the game and blanked it).
      expect(tester.takeException(), isNull);
      expect(
        tester.state(find.byWidgetPredicate((w) => w is GameWidget)),
        same(gameState),
      );
      await tester.pump(
        const Duration(seconds: 4),
      ); // let the hint timer finish
    });

    testWidgets('Does not display SOLVED initially', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(home: GameScreen(puzzleId: '1')),
        ),
      );

      // Allow initial game timers to fire
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('SOLVED'), findsNothing);
    });

    testWidgets('Zen solve shows HARMONIZED and saves no progress', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(home: GameScreen(zen: true)),
        ),
      );
      expect(find.text('Zen'), findsOneWidget);

      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      final game = tester
          .widget<GameWidget<SquigGame>>(find.byType(GameWidget<SquigGame>))
          .game!;
      game.debugSolve();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(game.isComplete, isTrue);
      expect(find.text('HARMONIZED'), findsOneWidget);
      expect(find.text('NEXT'), findsOneWidget);
      expect(appState.completedLevelsCount, 0);
    });
    Widget routed(String location) => ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: location,
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('HOME')),
            GoRoute(path: '/settings', builder: (_, _) => const Text('SETTINGS')),
            GoRoute(
              path: '/game/:id',
              builder: (_, s) => GameScreen(puzzleId: s.pathParameters['id']!),
            ),
          ],
        ),
      ),
    );

    SquigGame gameOf(WidgetTester tester) => tester
        .widget<GameWidget<SquigGame>>(find.byType(GameWidget<SquigGame>))
        .game!;

    testWidgets('Pause button pauses, RESUME resumes', (tester) async {
      await tester.pumpWidget(routed('/game/1'));
      await tester.pump(const Duration(seconds: 2));
      final game = gameOf(tester);

      await tester.tap(find.byTooltip('Pause'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('PAUSED'), findsOneWidget);
      expect(game.paused, isTrue);

      await tester.tap(find.text('RESUME'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('PAUSED'), findsNothing);
      expect(game.paused, isFalse);
    });

    testWidgets('Back pauses, second back goes home', (tester) async {
      await tester.pumpWidget(routed('/game/1'));
      await tester.pump(const Duration(seconds: 2));

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('PAUSED'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('A covering route pauses the engine until it is popped', (
      tester,
    ) async {
      await tester.pumpWidget(routed('/game/1'));
      await tester.pump(const Duration(seconds: 2));
      final game = gameOf(tester);

      GoRouter.of(tester.element(find.byType(GameScreen))).push('/settings');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('SETTINGS'), findsOneWidget);
      expect(game.paused, isTrue);

      GoRouter.of(tester.element(find.text('SETTINGS'))).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(game.paused, isFalse);
      expect(find.text('PAUSED'), findsNothing);
    });

    testWidgets('Going inactive pauses the level', (tester) async {
      await tester.pumpWidget(routed('/game/1'));
      await tester.pump(const Duration(seconds: 2));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(milliseconds: 400));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('PAUSED'), findsOneWidget);
      expect(gameOf(tester).paused, isTrue);
    });

    testWidgets('Solved card shows moves and stars; pause is ignored', (
      tester,
    ) async {
      await tester.pumpWidget(routed('/game/1'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      final game = gameOf(tester);
      game.debugSolve();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('SOLVED'), findsOneWidget);
      expect(
        find.text('MOVES ${game.movesUsed} / ${game.levelSpec.maxMoves}'),
        findsOneWidget,
      );
      final stars = appState.getResult(1)!.stars;
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(stars));

      await tester.tap(find.byTooltip('Pause'));
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('PAUSED'), findsNothing);
      expect(find.text('HOME'), findsOneWidget);
    });
  });
}
