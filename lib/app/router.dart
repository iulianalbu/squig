import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:squig/features/home/presentation/home_screen.dart';
import 'package:squig/features/game/presentation/game_screen.dart';
import 'package:squig/features/home/presentation/settings_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) =>
          _buildPageTransition(state: state, child: const HomeScreen()),
    ),
    GoRoute(
      path: '/game/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        // Pushed screens use the platform route: iOS swipe-back, Android predictive back.
        return MaterialPage(
          key: state.pageKey,
          child: GameScreen(puzzleId: id),
        );
      },
    ),
    GoRoute(
      path: '/zen',
      pageBuilder: (context, state) => _buildPageTransition(
        state: state,
        child: const GameScreen(zen: true),
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) =>
          MaterialPage(key: state.pageKey, child: const SettingsScreen()),
    ),
  ],
);

/// Quick cross-fade for tab switches (Levels, Zen).
CustomTransitionPage _buildPageTransition({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: child,
      );
    },
  );
}
