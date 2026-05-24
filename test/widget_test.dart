import 'package:flutter_test/flutter_test.dart';
import 'package:squig/app/squig_app.dart';

void main() {
  testWidgets('Smoke test: Renders Home Screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SquigApp());
    expect(find.text('Welcome to Squig!'), findsOneWidget);
  });
}
