import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/core/presentation/squig_shell.dart';
import 'package:squig/domain/models/app_state.dart';

// Stub pages keep the real shell but skip the Flame game.
Future<GoRouter> _pumpApp(WidgetTester tester, {String at = '/'}) async {
  SharedPreferences.setMockInitialValues({'completedLevelsCount': 4});
  final appState = AppState(await SharedPreferences.getInstance());
  Widget page(int index, String text) => SquigShell(
    currentIndex: index,
    child: Center(child: Text(text)),
  );
  final router = GoRouter(
    initialLocation: at,
    routes: [
      // const like the real HomeScreen: a route change does not rebuild it.
      GoRoute(path: '/', builder: (_, _) => const _Home()),
      GoRoute(
        path: '/game/:id',
        builder: (_, s) => page(1, 'game ${s.pathParameters['id']}'),
      ),
      GoRoute(path: '/zen', builder: (_, _) => page(2, 'zen')),
    ],
  );
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: appState,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  return router;
}

// Routing resolves async, then the page transition runs.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('Play opens the next level from any tab', (tester) async {
    await _pumpApp(tester, at: '/zen');
    await tester.tap(find.bySemanticsLabel('Play next level'));
    await _settle(tester);
    expect(find.text('game 5'), findsOneWidget);
  });

  testWidgets('pushed page shows a back button, root shows menu', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.byTooltip('Menu'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Play next level'));
    await _settle(tester);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('go home from a pushed page shows menu, not back', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Play next level'));
    await _settle(tester);
    expect(find.byType(BackButton), findsOneWidget);
    router.go('/');
    await _settle(tester);
    expect(find.text('home'), findsOneWidget);
    expect(find.byTooltip('Menu'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('nav items are at least 44pt tall', (tester) async {
    await _pumpApp(tester);
    final size = tester.getSize(
      find.ancestor(of: find.text('ZEN'), matching: find.byType(InkWell)),
    );
    expect(size.height, greaterThanOrEqualTo(44));
  });
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) =>
      const SquigShell(currentIndex: 0, child: Center(child: Text('home')));
}
