---
todos:
  - id: "phase-0-skeleton"
    content: "Phase 0: Flutter/Flame init + folder tree + PuzzleSpec models + navigation"
    status: completed
  - id: "phase-1-window-logic"
    content: "Phase 1: Grid-locked 3x3, piece swapping, 'window' masking of a moving background"
    status: completed
  - id: "phase-2-topological-bg"
    content: "Phase 2: Procedural topological line background generation"
    status: completed
  - id: "phase-3-polish"
    content: "Phase 3: Swap animations, win state, shuffle validation"
    status: completed
  - id: "phase-4-persistence"
    content: "Phase 4: Difficulty settings, persistence, menus"
    status: completed
  - id: "phase-5-polish"
    content: "Phase 5: Product Polish (Shuffle animations, Solved effects, bug fixes)"
    status: completed
---
# Squig (Revised) — Grid-Locked Moving Window Puzzle

This plan has been revised based on user feedback. The core mechanic is no longer about dragging scattered squiggly pieces together. Instead, it is a grid-locked puzzle where pieces swap places. Each piece acts as a "window" into a global, moving background pattern (like topological lines).

**IMPORTANT WORKFLOW RULE:** At the end of every phase, the agent MUST present the completed work to the user for verification, request feedback, and obtain explicit approval before beginning the next phase.

---

## Core game design (Revised)

**Loop in one sentence:** A 3x3 grid of square pieces contains shuffled "windows" into a globally moving background pattern; the player swaps pieces to reconstruct the continuous moving image.

1. **Grid:** Fixed 3×3 square grid = **9 pieces**. No gaps, no scattered pieces.
2. **The "Image":** There is a continuous background pattern (like topographical lines) that is constantly moving (e.g., panning or bouncing like a DVD screensaver) behind the grid.
3. **The "Window" Mechanic:** Each of the 9 pieces acts as a clipping mask. A piece only ever shows the specific section of the moving background that corresponds to its *home* (correct) coordinate in the grid, regardless of where the piece currently is.
4. **Interaction:** The player drags one piece onto another to **swap** their positions in the grid.
5. **Visual Feedback:** Because the pieces are in the wrong slots, the moving lines inside a piece will not align with its neighbors. As the background moves, the disjointed nature of the wrong pieces becomes obvious.
6. **Win (complete puzzle):** All **9 pieces** are swapped into their correct home positions. The moving background now appears completely continuous across all grid seams.

---

## Folder architecture (Flutter + Flame)

```
squig/
  lib/
    main.dart
    app/
      router.dart
    core/
      constants.dart
    domain/
      models/
    features/
      game/
        presentation/
          squig_game.dart         # FlameGame subclass
          piece_component.dart    # handles drag-to-swap and window clipping
          moving_background.dart  # the global moving pattern
          game_screen.dart
        application/
          swap_controller.dart
      generation/
        domain/
          topological_pattern.dart # generates the squiggly background lines
```

---

## Phased roadmap

**Verification Rule:** The agent must pause and ask the user for feedback after completing each phase.

### Phase 0 — Project skeleton (Completed)
- Flutter project init, Flame dependencies, basic routing, and data models.

### Phase 1 — Window Logic & Sliding Swaps
- Implement `MovingBackground` (a simple moving shape or placeholder pattern to test the windowing).
- Implement the 3x3 grid of `PieceComponent`s.
- Implement the **Window Logic**: In the `render` method of each piece, translate the canvas so that it clips and draws the `MovingBackground` based on the piece's *homeIndex*, not its current physical position.
- Implement **Sliding Swaps**: Pieces cannot be "grabbed" or moved freely. Instead, they **slide** into adjacent slots (swapping positions with the neighbor) via swipes or constrained drags.
- **Verification:** User must confirm that pieces slide and swap correctly and that the "window" effect makes the background look fractured until solved.

### Phase 2 — Topological Background
- Replace the placeholder background with procedural, squiggly topological lines (similar to the provided reference images).
- Ensure the pattern covers a large enough area so that it can pan/move continuously without revealing edges within the 3x3 window area.
- **Verification:** User must confirm the aesthetic of the moving lines matches their vision.

### Phase 3 — Game Polish (Animations & Win State)
- Add smooth translation animations when pieces swap (instead of snapping instantly).
- Implement the win condition: detect when all pieces `currentSlot == homeIndex`.
- Implement a visually pleasing "Puzzle Complete" state.
- Ensure the initial shuffle is solvable and random.
- **Verification:** User must confirm the game loop feels satisfying from start to win.

### Phase 4 — Menus & Settings
- Main menu UI.
- Settings for difficulty (e.g., speed of the moving background, complexity of the topological lines).
- State persistence (saving progress or settings).
- **Verification:** User must confirm the app feels like a complete product.
