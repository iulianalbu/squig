import 'dart:math' as math;
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:squig/core/utils/haptics.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/core/presentation/topological_background.dart';
import 'package:squig/core/presentation/squig_logo.dart';

class SquigShell extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subTitle;
  final Widget? leading;
  final List<Widget>? actions;
  final int currentIndex;

  const SquigShell({
    super.key,
    required this.child,
    this.title,
    this.subTitle,
    this.leading,
    this.actions,
    this.currentIndex = 1,
  });

  /// Header height including the status bar inset.
  static double headerHeight(BuildContext context) =>
      70 + math.max(40, MediaQuery.paddingOf(context).top);

  /// Bottom nav height including the home-indicator inset.
  static double navHeight(BuildContext context) =>
      70 + math.max(20, MediaQuery.paddingOf(context).bottom);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      extendBodyBehindAppBar: true,
      drawer: _buildDrawer(context),
      // Edge drags belong to the board; the menu button opens the drawer.
      drawerEnableOpenDragGesture: false,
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
                  height: headerHeight(context),
                  padding: EdgeInsets.only(
                    top: headerHeight(context) - 70,
                    left: 16,
                    right: 16,
                  ),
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
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // No GlobalKey here: a new key per build remounted the whole
                      // screen on every setState, disposing the running game.
                      leading ??
                          (canPop
                              ? const BackButton(color: Colors.white)
                              : Builder(
                                  builder: (context) => IconButton(
                                    tooltip: 'Menu',
                                    icon: const Icon(
                                      Icons.menu,
                                      color: Colors.white,
                                    ),
                                    onPressed: () =>
                                        Scaffold.of(context).openDrawer(),
                                  ),
                                )),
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
                              ),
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
              style: GoogleFonts.jetBrainsMono(
                color: Colors.white24,
                fontSize: 10,
                letterSpacing: 2,
              ),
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
    void play() {
      final path = '/game/${context.read<AppState>().completedLevelsCount + 1}';
      // From Zen, replace it: a game pushed over Zen keeps Zen's Flame loop
      // and drone running offstage.
      currentIndex == 2 ? context.go(path) : context.push(path);
    }

    return Container(
      height: navHeight(context),
      padding: EdgeInsets.only(
        bottom: navHeight(context) - 70,
        left: 24,
        right: 24,
      ),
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
            child: Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  _navTap(
                    0,
                    'Levels',
                    () => context.go('/'),
                    _buildNavItem(Icons.grid_view, 'LEVELS', 0),
                  ),
                  _navTap(1, 'Play next level', play, _buildPlayItem(1)),
                  _navTap(
                    2,
                    'Zen',
                    () => context.go('/zen'),
                    _buildNavItem(Icons.self_improvement, 'ZEN', 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navTap(int index, String label, VoidCallback go, Widget child) {
    final isActive = currentIndex == index;
    void onTap() {
      if (isActive) return;
      Haptics.light();
      go();
    }

    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        excludeSemantics: true,
        onTap: onTap, // excludeSemantics drops the InkWell's own tap action
        child: InkWell(
          onTap: onTap,
          child: SizedBox(height: 56, child: Center(child: child)),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = currentIndex == index;
    return Opacity(
      opacity: isActive ? 1.0 : 0.6,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayItem(int index) {
    final isActive = currentIndex == index;
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF00DDDD).withValues(alpha: 0.2)
            : const Color(0xFF00DDDD).withValues(alpha: 0.1),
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
    );
  }
}
