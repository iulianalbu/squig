import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:squig/features/home/presentation/home_screen.dart';
import 'package:squig/features/game/presentation/game_screen.dart';
import 'package:squig/features/game/presentation/zen_mode_screen.dart';
import 'package:squig/features/home/presentation/settings_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => _buildPageTransition(
        state: state,
        child: const HomeScreen(),
      ),
    ),
    GoRoute(
      path: '/game/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        return _buildPageTransition(
          state: state,
          child: GameScreen(puzzleId: id),
        );
      },
    ),
    GoRoute(
      path: '/zen',
      pageBuilder: (context, state) => _buildPageTransition(
        state: state,
        child: const ZenModeScreen(),
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _buildPageTransition(
        state: state,
        child: const SettingsScreen(),
      ),
    ),
  ],
);

/// A custom "Liquid Fade" transition that feels meditative and premium.
CustomTransitionPage _buildPageTransition({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 400),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
      );
      
      final scale = Tween<double>(begin: 0.96, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );

      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: scale,
          child: child,
        ),
      );
    },
  );
}
