import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:squig/core/utils/haptics.dart';
import 'package:squig/domain/models/level_glyph.dart';
import 'package:squig/core/presentation/squig_shell.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/domain/models/phase.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// null = follow the phase of the next level to play.
  int? _browsedIndex;
  int? _browsedFrom;
  int? _shownPhase;
  int _slideDir = 1;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final nextLevel = appState.completedLevelsCount + 1;
    final currentIndex = Phase.ofLevel(nextLevel).index;
    // Progress moved to a new phase since browsing: follow it again.
    if (_browsedFrom != currentIndex) _browsedIndex = null;
    _browsedFrom = currentIndex;
    // Browse unlocked phases plus one locked preview.
    final maxIndex = currentIndex + 1;
    final phase = Phase((_browsedIndex ?? currentIndex).clamp(0, maxIndex));
    final isPhaseLocked = !appState.isLevelUnlocked(phase.firstLevel);
    if (phase.index != _shownPhase) {
      _slideDir = phase.index >= (_shownPhase ?? phase.index) ? 1 : -1;
      _shownPhase = phase.index;
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Widget switcher(
      Widget child, {
      Alignment align = Alignment.topLeft,
    }) => AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      layoutBuilder: (current, previous) =>
          Stack(alignment: align, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        // Incoming slides in from the travel direction, outgoing leaves opposite.
        final incoming = child.key == ValueKey(phase.index);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: Offset((incoming ? 0.15 : -0.15) * _slideDir, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
    final completedInPhase =
        (appState.completedLevelsCount - phase.firstLevel + 1).clamp(
          0,
          Phase.levelsPerPhase,
        );

    return SquigShell(
      currentIndex: 0,
      child: Padding(
        padding: EdgeInsets.only(
          top: SquigShell.headerHeight(context),
          bottom: SquigShell.navHeight(context) + 10,
        ),
        child: Column(
          children: [
            // STATIC HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    // Bottom-aligned like the row, so a taller locked header doesn't jump.
                    child: switcher(
                      align: Alignment.bottomLeft,
                      Column(
                        key: ValueKey(phase.index),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (isPhaseLocked) ...[
                                Icon(
                                  Icons.lock_outline,
                                  size: 13,
                                  color: const Color(
                                    0xFF00DDDD,
                                  ).withValues(alpha: 0.7),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                phase.label.toUpperCase(),
                                style: GoogleFonts.jetBrainsMono(
                                  color: const Color(
                                    0xFF00DDDD,
                                  ).withValues(alpha: 0.7),
                                  fontSize: 12,
                                  letterSpacing: 5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              phase.name,
                              maxLines: 1,
                              style: GoogleFonts.inter(
                                color: isPhaseLocked
                                    ? Colors.white38
                                    : Colors.white,
                                fontSize: 36, // Bigger title
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.0,
                              ),
                            ),
                          ),
                          if (isPhaseLocked) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Complete ${Phase(phase.index - 1).name} to unlock',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF839493),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _phaseChevron(
                    Icons.chevron_left,
                    'Previous phase',
                    phase.index > 0
                        ? () => setState(() => _browsedIndex = phase.index - 1)
                        : null,
                  ),
                  _phaseChevron(
                    Icons.chevron_right,
                    'Next phase',
                    phase.index < maxIndex
                        ? () => setState(() => _browsedIndex = phase.index + 1)
                        : null,
                  ),
                ],
              ),
            ),

            // SCROLLABLE LEVELS
            Expanded(
              child: switcher(
                ListView.separated(
                  key: ValueKey(phase.index),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: Phase.levelsPerPhase,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 20), // More breathing room
                  itemBuilder: (context, index) {
                    final levelNumber = phase.firstLevel + index;
                    final isUnlocked = appState.isLevelUnlocked(levelNumber);
                    final isCompleted = appState.isLevelCompleted(levelNumber);
                    final isNext = levelNumber == nextLevel;
                    final result = appState.getResult(levelNumber);

                    return _buildLevelTile(
                      context,
                      levelNumber,
                      isUnlocked,
                      isCompleted,
                      isNext,
                      isPhaseLocked,
                      result?.bestMoves,
                      nextLevel,
                    );
                  },
                ),
              ),
            ),

            // STATIC MASTERY (Progress Slats)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: _buildMasterySlats(
                completedInPhase,
                Phase.levelsPerPhase,
                reduceMotion,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _phaseChevron(IconData icon, String tooltip, VoidCallback? onPressed) {
    return IconButton(
      icon: Icon(icon, size: 28),
      tooltip: tooltip,
      color: const Color(0xFF00DDDD),
      disabledColor: const Color(0xFF232C2B),
      onPressed: onPressed,
    );
  }

  Widget _buildMasterySlats(int completed, int total, bool reduceMotion) {
    final progress = (completed / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Phase Mastery'.toUpperCase(),
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF839493),
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF00DDDD),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: List.generate(8, (index) {
            final activeCount = (progress * 8).round();
            final isActive = index < activeCount;
            return Expanded(
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                height: 5, // Slightly thicker slats
                margin: EdgeInsets.only(right: index == 7 ? 0 : 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF00DDDD)
                      : const Color(0xFF192121),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: const Color(
                              0xFF00DDDD,
                            ).withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildLevelTile(
    BuildContext context,
    int number,
    bool isUnlocked,
    bool isCompleted,
    bool isNext,
    bool isPhaseLocked,
    int? bestMoves,
    int nextLevel,
  ) {
    return _LevelTile(
      builder: (onHighlightChanged) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            // Stronger atmospheric shadow for all tiles
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
            if (isNext)
              BoxShadow(
                color: const Color(0xFF00DDDD).withValues(alpha: 0.2),
                blurRadius: 25,
                spreadRadius: -5,
              ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              if (isUnlocked) {
                Haptics.light();
                context.push('/game/$number');
                return;
              }
              Haptics.blocked();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text('Finish level $nextLevel first')),
                );
            },
            onHighlightChanged: onHighlightChanged,
            borderRadius: BorderRadius.circular(24),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              decoration: BoxDecoration(
                color: isNext
                    ? const Color(0xFF151D1D).withValues(alpha: 0.8)
                    : const Color(0xFF0D1515).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isNext
                      ? const Color(0xFF00DDDD).withValues(alpha: 0.8)
                      : isCompleted
                      ? const Color(0xFF00DDDD).withValues(alpha: 0.3)
                      : const Color(0xFF232C2B),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  // Level Badge
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isNext
                          ? const Color(0xFF00DDDD)
                          : Colors.black.withValues(alpha: 0.3),
                      border: Border.all(
                        color: isNext
                            ? Colors.transparent
                            : const Color(0xFF3A4A49),
                        width: 2,
                      ),
                      boxShadow: isNext
                          ? [
                              const BoxShadow(
                                color: Color(0xFF00DDDD),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      number.toString().padLeft(2, '0'),
                      style: GoogleFonts.jetBrainsMono(
                        color: isNext ? Colors.black : const Color(0xFF839493),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LevelGlyph.forLevel(number).title,
                          style: GoogleFonts.inter(
                            color: isUnlocked
                                ? Colors.white
                                : const Color(0xFF839493),
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isCompleted
                              ? (bestMoves == null
                                    ? 'Completed'
                                    : 'Completed • $bestMoves MV')
                              : isNext
                              ? 'Active Session'
                              : isUnlocked
                              ? 'Ready to play'
                              : isPhaseLocked
                              ? 'Chapter Locked'
                              : 'Locked',
                          style: GoogleFonts.inter(
                            color: isNext
                                ? const Color(0xFF00DDDD)
                                : const Color(
                                    0xFF839493,
                                  ).withValues(alpha: 0.8),
                            fontSize: 14,
                            fontWeight: isNext
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // State Icon
                  if (isCompleted)
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF00DDDD),
                      size: 30,
                    )
                  else if (!isUnlocked)
                    const Icon(
                      Icons.lock_outline,
                      color: Color(0xFF5A6A69),
                      size: 24,
                    )
                  else if (isNext)
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Color(0xFF00DDDD),
                      size: 18,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Owns the press scale so a press rebuilds one tile, not the whole list.
class _LevelTile extends StatefulWidget {
  final Widget Function(ValueChanged<bool> onHighlightChanged) builder;
  const _LevelTile({required this.builder});

  @override
  State<_LevelTile> createState() => _LevelTileState();
}

class _LevelTileState extends State<_LevelTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      // Shadows live outside the Material: ink painting clips to its bounds.
      child: widget.builder((v) => setState(() => _pressed = v)),
    );
  }
}
