# SQUIG: Project Handoff

## Overview
**SQUIG** has been evolved from a basic prototype into a high-end, meditative "Neon Zen" puzzle game. The project features a robust procedural generation engine, a sophisticated glassmorphism design system, and deep sensory feedback.

---

## Core Features & Mechanics

### 1. Procedural Level Engine
- **Deterministic Levels**: The `LevelEngine` generates infinite levels based on the level number.
- **Difficulty Scaling**: 
  - **Grid Size**: Automatically scales from 3x3 (Levels 1-9) to 4x4 (Levels 10-19) to 5x5 (Levels 20+).
  - **Obstacles**: Locked "Rusted" blocks that cannot be moved start appearing at Level 08.
  - **Par Limits**: Dynamic move limits based on grid size and level difficulty.
- **Boss Levels**: Every 5th level features a unique distorted geometric focal point (Triangle, Diamond, etc.) integrated into the topology.

### 2. 'Neon Zen' Design System
- **Void-Centric Palette**: Optimized for AMOLED displays with `#000000` backgrounds.
- **Glassmorphism**: A custom `SquigShell` provides 20px backdrop-blurred App Bars and Bottom Navigation.
- **Animated Background**: A `TopologicalBackground` using `CustomPainter` draws pulsing, rotating contour lines.
- **Piece Overhaul**: Pieces feature "Liquid Glass" textures, 3D highlights, and interactive glowing borders.
- **Typography**: Integrated **Inter** for UI and **JetBrains Mono** for data/technical labels.

### 3. Sensory Feedback (Audio & Juice)
- **Reactive Ambient**: 6 themed music loops (Classic, Cyber, Neon, Ocean, Jungle, Desert) that get louder as you correctly place pieces.
- **Tactile SFX**: Custom triggers for Slide, Shuffle Thud, and Victory.
- **Visual Juice**: 
  - Particle sparks on piece slide and victory bursts.
  - Subsync Camera Shake upon completion of the shuffle animation.
  - Cinematic introduction with elastic fly-ins.

### 4. Meta-Progression
- **Persistent Storage**: Saves completed levels, best moves, and stars using `SharedPreferences`.
- **Scoring**: 3-star rating system based on move efficiency.
- **Level Selection**: A premium vertical list with staggered entry animations and mastery indicators.

---

## Implementation Details

### System Integration
- **Orientation**: Locked to **Portrait Only** (enforced in Flutter, Android Manifest, and iOS Info.plist).
- **Immersive Mode**: Enabled `SystemUiMode.immersiveSticky` to hide all system UI elements.
- **Branding**: 
  - Procedural "S" logo used throughout the app.
  - Branded App Icon with Android Adaptive support and custom neon glow layer.
- **Transitions**: Custom "Liquid Fade" (Fade + Scale) transitions between all screens (500ms duration).

### Performance (120 FPS Pass)
- **HUD Caching**: The progress "Glow-Slats" are cached as a `Picture` and only redrawn on change.
- **Render Optimization**: Reduced BackdropFilter sigma and used `RepaintBoundary` to isolate high-cost animations.
- **Anti-Aliasing**: Strategically disabled on background lines to maintain high frame rates on mobile devices.

---

## Technical Architecture
- **Framework**: Flutter + Flame Game Engine.
- **State Management**: `Provider` for global AppState.
- **Navigation**: `go_router` with custom Page Transitions.
- **Audio**: `flame_audio` for SFX and long-loop ambient tracks.
- **Geometry**: Custom `SquiggleGrid` for generating interlocking piece paths.

---

## Developer Utilities
- **Debug Solve**: An orange "Bug" button in the header instantly solves the puzzle for rapid testing.
- **Hint System**: 3 hints per level revealing correct piece indices and position status.

---
**Status**: Gold Master Ready.
**Version**: 1.0.0
