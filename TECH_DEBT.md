# Technical Debt — Squig

This file tracks known issues and architectural shortcuts that need to be addressed in future polish passes.

## UI & Layout

### 1. 3x3 Grid Centering Issue
- **Status:** Open
- **Description:** The 3x3 puzzle grid appears off-centered (shifted left) on some devices/resolutions. 
- **Attempts Made:** 
    - Manual coordinate offsets based on `size`.
    - `CameraComponent.withFixedResolution`.
    - Manual `viewfinder.zoom` and `viewfinder.anchor = center` in `onGameResize`.
    - Flutter-side `Center` + `AspectRatio` centering of the `GameWidget`.
- **Potential Root Cause:** Possible mismatch between Flutter's `GameWidget` layout constraints and Flame's internal `size` initialization. Needs investigation into the parent widget hierarchy and Flame viewport configurations.

### 2. Touch/Input Misalignment
- **Status:** Open
- **Description:** Touched items do not match the visual index (e.g., touching one piece moves another).
- **Potential Root Cause:** Directly tied to Issue #1. If the visual grid is shifted but the Flame coordinate system is not, hit-testing will be offset.

## Performance
- (None currently, Phase 2 optimization addressed initial lag)
