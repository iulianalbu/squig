import 'package:go_router/go_router.dart';
import 'package:squig/features/home/presentation/home_screen.dart';
import 'package:squig/features/game/presentation/game_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/game/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return GameScreen(puzzleId: id);
      },
    ),
  ],
);
