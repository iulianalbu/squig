---
todos:
  - id: "phase-0-skeleton"
    content: "Phase 0: Flutter/Flame init + folder tree + PuzzleSpec models + navigation"
    status: completed
  - id: "phase-1-static"
    content: "Phase 1: Straight 3x3 slice, drag-and-snap, puzzle complete"
    status: pending
  - id: "phase-2-squiggle"
    content: "Phase 2: Squiggly shared-edge grid + masked pieces + seam layer"
    status: pending
  - id: "phase-3-bounce"
    content: "Phase 3: Masked moving block (DVD bounce) over squiggle layer + blend"
    status: pending
  - id: "phase-4-generate"
    content: "Phase 4: Image picker + isolate generation + persist puzzles"
    status: pending
  - id: "phase-5-polish"
    content: "Phase 5: Difficulty, persistence, errors, perf pass for v1"
    status: pending
---
# Squig — phased plan (architecture + stack + roadmap)

Repo is greenfield. This plan assumes **Android v1**, with optional iOS later, and puzzles from **user photo + procedural fallback** unless you narrow scope.

---

## Kotlin vs Flutter (recommendation)

| Criterion | Flutter + [Flame](https://flame-engine.org/) | Kotlin + Jetpack Compose (Canvas) |
|-----------|-----------------------------------------------|-----------------------------------|
| Time to first playable | Faster: game loop, sprites, drag built-in | Slower: you wire loop + hit-testing |
| Masked overlay + drag | Strong fit (`ClipComponent`, `BlendMode`, gestures) | Strong fit (`clipPath`, `PorterDuff`) |
| Auto-generation (image cut) | Dart isolate or small Kotlin module via FFI later | Native `Bitmap`, `Path`, masks — natural on-device |
| Android feel / perf | Very good; one extra engine layer | Best; no bridge |
| iOS later | Same codebase | Separate app |

**Recommendation:** **Flutter + Flame** for phases 0–3 (quick win, one codebase). Move **heavy image slicing** to a **pure-Dart package** first; extract to Kotlin only if generation is too slow on low-end devices.

If you are **Android-only forever** and already strong in Kotlin, **Compose + Canvas** is equally valid — same phases, different folders (see below).

```mermaid
flowchart LR
  subgraph input [User input]
    Photo[Photo pick]
    Seed[Seed or settings]
  end
  subgraph gen [Generation]
    Slice[Squiggly 3x3 slice]
    Spec[PuzzleSpec JSON]
  end
  subgraph runtime [Game runtime]
    Loop[Flame game loop]
    Seams[Squiggle seam layer]
    Block[Masked DVD block]
    Drag[Drag and snap pieces]
  end
  Photo --> Slice
  Seed --> Slice
  Slice --> Spec
  Spec --> Loop
  Loop --> Seams
  Loop --> Block
  Loop --> Drag
  Seams --> Block
```

---

## Core game design (locked for planning)

**Loop in one sentence:** Nine **still** puzzle pieces are scattered; the player drags them into place; a **masked DVD block** moves over the squiggle lines (visual layer only); when all pieces form the solved image, the puzzle is **complete**.

1. **Grid:** 3×3 = **9 pieces** (fixed for v1).
2. **Pieces are still:** No piece velocity, bounce, or idle animation. A piece only moves while the user drags it; on release it stays put until dragged again.
3. **Cuts:** Shared **squiggly boundaries** (Bezier curves), not straight grid lines — edges interlock. Each piece bitmap is **masked** to its squiggle cell (Phase 2).
4. **Squiggle layer:** Visible **seam/path layer** (same `squiggle_grid` geometry as cuts). The DVD block travels over this layer.
5. **Only the DVD block moves:** One **masked block** bounces on screen edges (`vx`, `vy`, reflect on bounds). The block has its own mask (`clipPath` or alpha asset). Nothing else animates in v1.
6. **Blend:** Block composites with the squiggle layer so it reads as part of the lines (soft mask edges + `BlendMode`; optional feather).
7. **Play:** Drag pieces anywhere on the board; **snap** to home cell when close enough. The moving block can **occlude** parts of the board (harder to see/drag) but does not move pieces and does not gate input in v1.
8. **Win (complete puzzle):** All **9 pieces** snapped to their solved grid positions (optionally require stable for ~500ms). Then show complete state / success UI. The DVD block keeps moving or fades — polish in Phase 5.
9. **Generation:** User image or procedural source → 9 masked piece bitmaps + seam paths + block mask + per-piece home transform.

---

## Folder architecture (start here — Phase 0)

### Option A — Flutter + Flame (recommended)

```
squig/
  pubspec.yaml
  analysis_options.yaml
  lib/
    main.dart
    app/
      squig_app.dart              # MaterialApp, routes
      router.dart
    core/
      constants.dart
      extensions/
      utils/                      # math, clamp, reflect velocity
    domain/
      models/
        puzzle_spec.dart          # id, seed, pieces[], source
        piece_spec.dart           # index, clipPath, homeRect, bitmap ref
        block_mask_spec.dart      # mask path/asset, size, blend hints
        game_settings.dart
      repositories/
        puzzle_repository.dart    # load/save generated puzzles
    features/
      home/
        presentation/
          home_screen.dart        # play, pick image, settings
      generation/
        application/
          puzzle_generator.dart   # orchestrates slice pipeline
        domain/
          squiggle_grid.dart      # build 3x3 squiggly seam paths
          image_slicer.dart       # mask + export 9 images
        infrastructure/
          image_picker_adapter.dart
      game/
        presentation/
          squig_game.dart         # FlameGame subclass
          piece_component.dart    # masked sprite + drag
          seam_layer_component.dart   # squiggly lines (shared geometry)
          moving_block_component.dart # masked sprite, DVD motion, blend
          game_screen.dart        # GameWidget wrapper
        application/
          snap_controller.dart    # distance to home, snap rules
          puzzle_completion.dart  # all 9 home → complete
          block_motion.dart         # single-entity wall reflection (DVD)
          mask_compositor.dart      # clip + blendMode + feather helpers
    l10n/                         # optional later
  assets/
    placeholders/
  test/
    domain/
    features/generation/
    features/game/
  android/                        # standard Flutter android/
```

**Dependency direction:** `presentation → application → domain`; `infrastructure` implements ports used by `application`. **No** UI imports inside `domain/`.

### Option B — Kotlin + Compose (Android-only)

```
app/src/main/kotlin/com/squig/squig/
  SquigApplication.kt
  app/                    # NavHost, theme
  core/                   # math, Result wrappers
  domain/
    model/                # PuzzleSpec, PieceSpec
    usecase/              # GeneratePuzzle, LoadPuzzle
  data/
    repository/
    local/                # DataStore, files dir for tile PNGs
  feature/
    home/
    generation/           # squiggle paths, Bitmap slicer
    game/                 # Compose Canvas + Choreographer loop
```

Same **logical layers**; only tooling differs.

---

## Data model (shared concept both stacks)

```dart
// Conceptual — language-agnostic
PuzzleSpec {
  id, seed, width, height,
  source: { type: photo|procedural, uri? },
  seamPaths: [...],              // squiggle layer geometry
  blockMask: { clipPathSvg, assetPath? },
  pieces: [
    { index: 0..8, homeRow, homeCol, clipPathSvg, assetPath }
  ]
}
```

Persist generated puzzles under app documents dir: `puzzles/{id}/meta.json` + `piece_0.png` … `piece_8.png`.

---

## Phased roadmap

### Phase 0 — Project skeleton (no gameplay)
- Init Flutter project in `squig` (package name `squig`).
- Add Flame, `image_picker` (or `file_picker`), `path_provider`.
- Create folder tree above; empty screens: Home → Game.
- `PuzzleSpec` + `PieceSpec` models; `PuzzleRepository` stub (in-memory).
- **Exit:** App launches, navigates, tests pass for models.

### Phase 1 — Still pieces only (no DVD block)
- Placeholder image → **straight 3×3** cuts first (validate pipeline).
- Flame: 9 still `PieceComponent`s at **random** start positions; drag + **snap to home**; detect **puzzle complete** when all 9 home.
- Ghost outline optional (home grid faint).
- **Exit:** Full win flow with still pieces only — proves drag, snap, and completion before squiggles or DVD.

### Phase 2 — Squiggly cuts + seam layer (still static)
- Implement `lib/features/generation/domain/squiggle_grid.dart`: vertical/horizontal seams as sinusoidal or cubic Bezier offsets; consistent shared edges.
- Export **piece masks** and **seam paths** (and stub **block mask** path) from the same grid — single source of truth.
- Regenerate masks; verify adjacent edges match. Draw `seam_layer_component` in game (no block yet).
- **Exit:** 9 interlocking masked pieces + visible squiggly lines; no DVD block.

### Phase 3 — Masked DVD block (pieces unchanged)
Pieces remain **still** and use the same drag/snap/complete logic from Phase 1. This phase **only adds** the moving masked block.

**Render stack (bottom → top):**
1. Board + still masked pieces (scattered → user assembles)
2. `seam_layer_component` — squiggly lines
3. `moving_block_component` — masked, DVD motion, blended with seams
4. Piece being dragged (top z)

**Implementation:**
- `lib/features/game/application/block_motion.dart`: single entity `position + velocity`; wall reflect.
- Block mask from generator (squiggle-informed shape).
- `lib/features/game/application/mask_compositor.dart`: clip + `BlendMode` + feather vs seam layer.
- Wire existing **completion check**: when all 9 pieces snapped home → puzzle complete (block does not affect win logic).

**Exit:** Still pieces + drag/snap + win; masked block bounces at 60fps over squiggles; player can finish the puzzle while the block moves.

```mermaid
flowchart TB
  subgraph still [Still]
    Pieces[9 still pieces user drags]
  end
  subgraph motion [Moving]
    Block[Masked DVD block]
  end
  Pieces -->|snap all home| Win[Puzzle complete]
  BlockMotion[block_motion] --> Block
  Block -->|occludes view| Pieces
```

### Phase 4 — User-driven generation
- Home: pick image → resize (max 1024px) → run generator in **Isolate** (Flutter) to avoid jank.
- Store puzzle; “Play this puzzle” loads assets into game.
- Procedural fallback: gradient/noise image + seed for repeatability.
- **Exit:** New puzzle from gallery photo every run.

### Phase 5 — Product polish (v1 ship)
- Difficulty presets: block speed, mask size, snap tolerance, blend/feather strength.
- Progress: completed count, last puzzle id.
- Haptics on snap; simple SFX optional.
- Empty/error states (permission denied, generation failed).
- **Exit:** Playable v1 on mid-range Android (target 60fps, 9 sprites).

### Phase 6 — Later (out of v1 scope)
- Cloud sync / share puzzle link.
- iOS build from same Flutter tree.
- Level packs, daily seed, achievements.

---

## Technical notes (avoid rework)

1. **Coordinate systems:** Solved layout in normalized `0..1` grid space; scale to screen in one place (`GameSize` / `worldSize`).
2. **Hit testing:** Piece pick uses bounding rect (block does not consume touches in v1).
3. **Generation determinism:** Same `seed` → same seams, piece masks, and block mask silhouette.
4. **Masks everywhere:** Pieces, block, and optional seam stroke masks share one geometry source (`squiggle_grid`) to avoid drift.
5. **Testing without UI:** Unit-test `squiggle_grid`, `block_motion` reflection, snap distance, mask intersection; golden-test seam + block composite frame in `test/fixtures/`.

---

## What to decide before Phase 0 implementation

Defaults assumed above; change plan if you want otherwise:

- **Platform:** Android only → Kotlin path is fine; Android + iOS → stay Flutter.
- **Input:** Photo-only vs procedural-only vs both (plan uses **both**).
- **Block mask shape:** Squiggle-informed blob vs simple rounded rect (default: squiggle-informed from same seed).
- **On win:** Block keeps moving vs stops/fades (Phase 5 polish; default: brief success overlay, block optional fade).

---

## Suggested first implementation session (after you approve)

1. `flutter create` + Flame deps.
2. Scaffold `lib/` tree from Option A.
3. Phase 1 straight-cut static puzzle only — proves stack before squiggles or DVD.
