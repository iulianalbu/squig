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
      await tester.pump(const Duration(milliseconds: 1000));

      expect(find.text('LEVEL 1'), findsOneWidget);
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
      await tester.pump(const Duration(milliseconds: 1000));

      expect(find.text('SOLVED'), findsNothing);
    });
  });
}
