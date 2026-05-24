import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/app/squig_app.dart';
import 'package:squig/domain/models/app_state.dart';

void main() {
  testWidgets('Smoke test: Renders Home Screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final appState = AppState(prefs);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: const SquigApp(),
      ),
    );
    
    expect(find.text('SQUIG'), findsOneWidget);
  });
}
