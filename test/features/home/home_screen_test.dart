import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/home/presentation/home_screen.dart';

Future<void> _pumpHome(WidgetTester tester, int completed) async {
  SharedPreferences.setMockInitialValues({'completedLevelsCount': completed});
  final appState = AppState(await SharedPreferences.getInstance());
  await tester.pumpWidget(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const MaterialApp(home: HomeScreen()),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('fresh player sees phase one', (tester) async {
    await _pumpHome(tester, 0);
    expect(find.text('PHASE ONE'), findsOneWidget);
    expect(find.text('Synchronicity'), findsOneWidget);
    expect(find.text('01'), findsOneWidget);
  });

  testWidgets('after 15 levels defaults to phase two', (tester) async {
    await _pumpHome(tester, 15);
    expect(find.text('PHASE TWO'), findsOneWidget);
    expect(find.text('Divergence'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('can preview the next locked phase but not beyond', (
    tester,
  ) async {
    await _pumpHome(tester, 0);
    await tester.tap(find.byTooltip('Next phase'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Divergence'), findsOneWidget);
    expect(find.text('Complete Synchronicity to unlock'), findsOneWidget);
    final next = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.chevron_right),
        matching: find.byType(IconButton),
      ),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('tapping a locked tile explains how to unlock it', (
    tester,
  ) async {
    await _pumpHome(tester, 0);
    expect(find.text('Locked'), findsWidgets);
    expect(find.text('Chapter Locked'), findsNothing);
    await tester.tap(find.text('02'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Finish level 1 first'), findsOneWidget);
  });
}
