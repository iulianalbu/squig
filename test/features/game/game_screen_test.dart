import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/game/presentation/game_screen.dart';

void main() {
  group('GameScreen Header Tests', () {
    late AppState appState;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      appState = AppState(prefs);
    });

    testWidgets('Header displays puzzle ID and not SOLVED initially', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: GameScreen(puzzleId: 'test_puzzle'),
          ),
        ),
      );
      
      // Allow initial game timers to fire without waiting for infinite animations
      await tester.pump(const Duration(milliseconds: 1000));

      expect(find.text('TEST PUZZLE'), findsOneWidget);
      expect(find.text('SOLVED'), findsNothing);
    });

    testWidgets('Header displays SOLVED when level is completed', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: GameScreen(puzzleId: 'test_puzzle'),
          ),
        ),
      );

      // Allow initial game timers to fire
      await tester.pump(const Duration(milliseconds: 1000));

      // Simulate level completion
      appState.completeLevel('test_puzzle');
      await tester.pump(); // Just rebuild the UI

      expect(find.text('TEST PUZZLE'), findsOneWidget);
      expect(find.text('SOLVED'), findsOneWidget);
    });
  });
}
