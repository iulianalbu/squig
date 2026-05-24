import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:squig/features/game/presentation/squig_game.dart';
import 'package:squig/features/game/presentation/piece_component.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

void main() {
  group('SquigGame Logic', () {
    testWidgets('Pieces are added and scattered', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final appState = AppState(prefs);

      final game = SquigGame(puzzleId: 'test');
      
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: MaterialApp(
            home: Scaffold(
              body: GameWidget(game: game),
            ),
          ),
        ),
      );

      await game.ready();
      final pieces = game.children.query<PieceComponent>();
      expect(pieces.length, equals(9));
      
      for (final piece in pieces) {
        expect(piece.currentSlot, isNotNull);
      }
    });
  });
}
