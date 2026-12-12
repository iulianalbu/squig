import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/features/home/presentation/settings_screen.dart';

void main() {
  late AppState appState;

  Future<void> pumpSettings(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'completedLevelsCount': 7,
      'levelResults': '{"1":{"bestMoves":5,"stars":3}}',
    });
    appState = AppState(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
  }

  testWidgets('Toggling a switch saves the setting', (tester) async {
    await pumpSettings(tester);
    expect(appState.setting(Setting.soundEffects), isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(appState.setting(Setting.soundEffects), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('setting.soundEffects'), isFalse);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('Reset progress asks first, then clears levels only', (
    tester,
  ) async {
    await pumpSettings(tester);
    appState.setSetting(Setting.showHints, false);
    // ListView builds lazily; scroll the button into view and clear of the bottom nav.
    await tester.scrollUntilVisible(find.text('RESET PROGRESS'), 200);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('RESET PROGRESS'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('CANCEL'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(appState.completedLevelsCount, 7);

    await tester.tap(find.text('RESET PROGRESS'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('RESET'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(appState.completedLevelsCount, 0);
    expect(appState.getResult(1), isNull);
    expect(appState.setting(Setting.showHints), isFalse);
  });

  testWidgets('Tapping the label toggles the setting', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.text('Ambient Music'));
    await tester.pump();
    expect(appState.setting(Setting.ambientMusic), isFalse);
  });
}
