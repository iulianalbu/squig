import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
          child: const MaterialApp(
            home: GameScreen(puzzleId: '1'),
          ),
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
      final gameState = tester.state(find.byWidgetPredicate((w) => w is GameWidget));

      await tester.tap(find.byIcon(Icons.lightbulb));
      await tester.pump(const Duration(milliseconds: 100));

      // Rebuild must not remount the GameWidget (that disposed the game and blanked it).
      expect(tester.takeException(), isNull);
      expect(tester.state(find.byWidgetPredicate((w) => w is GameWidget)), same(gameState));
      await tester.pump(const Duration(seconds: 4)); // let the hint timer finish
    });

    testWidgets('Does not display SOLVED initially', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: GameScreen(puzzleId: '1'),
          ),
        ),
      );

      // Allow initial game timers to fire
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('SOLVED'), findsNothing);
    });

    testWidgets('Zen solve shows HARMONIZED and saves no progress',
        (WidgetTester tester) async {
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
      final game = tester.widget<GameWidget<SquigGame>>(
        find.byType(GameWidget<SquigGame>),
      ).game!;
      game.debugSolve();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(game.isComplete, isTrue);
      expect(find.text('HARMONIZED'), findsOneWidget);
      expect(find.text('NEXT'), findsOneWidget);
      expect(appState.completedLevelsCount, 0);
    });
  });
}
