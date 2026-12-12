import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:squig/core/presentation/topological_background.dart';
import 'package:squig/core/presentation/squig_logo.dart';

class SquigShell extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subTitle;
  final Widget? leading;
  final List<Widget>? actions;
  final int currentIndex;
  final Function(int)? onNavTap;

  const SquigShell({
    super.key,
    required this.child,
    this.title,
    this.subTitle,
    this.leading,
    this.actions,
    this.currentIndex = 1,
    this.onNavTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      extendBodyBehindAppBar: true,
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          const RepaintBoundary(
            child: TopologicalBackground(lineColor: Color(0xFF00DDDD)),
          ),
          child,
          
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  height: 110,
                  padding: const EdgeInsets.only(top: 40, left: 16, right: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1515).withValues(alpha: 0.7),
                    border: Border(
                      bottom: BorderSide(
                        color: const Color(0xFF00DDDD).withValues(alpha: 0.1),
                        width: 1,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      // No GlobalKey here: a new key per build remounted the whole
                      // screen on every setState, disposing the running game.
                      leading ?? Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          title ?? 'SQUIG',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.jetBrainsMono(
                            color: Colors.white,
                            fontSize: title == null ? 22 : 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: title == null ? 12 : 4,
                            shadows: [
                              const Shadow(
                                color: Color(0xFF00DDDD),
                                blurRadius: 15,
                              )
                            ],
                          ),
                        ),
                      ),
                      actions != null 
                        ? Row(children: actions!) 
                        : const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0D1515),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SquigLogo(size: 60),
                const SizedBox(height: 16),
                Text(
                  'SQUIG',
                  style: GoogleFonts.jetBrainsMono(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(Icons.grid_view, 'LEVEL SELECT', () {
            Navigator.pop(context);
            context.go('/');
          }),
          _buildDrawerItem(Icons.self_improvement, 'ZEN MODE', () {
            Navigator.pop(context);
            context.go('/zen');
          }),
          _buildDrawerItem(Icons.settings_outlined, 'SETTINGS', () {
            Navigator.pop(context);
            context.push('/settings');
          }),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'v1.0.0'.toUpperCase(),
              style: GoogleFonts.jetBrainsMono(color: Colors.white24, fontSize: 10, letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF00DDDD), size: 22),
      title: Text(
        label,
        style: GoogleFonts.jetBrainsMono(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 90,
      padding: const EdgeInsets.only(bottom: 20, left: 24, right: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF071010).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFF00DDDD).withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.grid_view, 'LEVELS', 0, () => context.go('/')),
                _buildPlayItem(1, () => onNavTap?.call(1)),
                _buildNavItem(Icons.self_improvement, 'ZEN', 2, () => context.go('/zen')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, VoidCallback onTap) {
    final isActive = currentIndex == index;
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: isActive ? 1.0 : 0.4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.jetBrainsMono(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayItem(int index, VoidCallback onTap) {
    final isActive = currentIndex == index;
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF00DDDD).withValues(alpha: 0.2) : const Color(0xFF00DDDD).withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF00DDDD).withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00DDDD).withValues(alpha: 0.3),
              blurRadius: isActive ? 20 : 15,
            ),
          ],
        ),
        child: const Icon(Icons.play_arrow, color: Colors.white, size: 30),
      ),
    );
  }
}
