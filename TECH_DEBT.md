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
- **Potential Root Cause:** Possible mismatch between Flutter's `GameWidget` layout constraints and Flame's internal `size` initialization. Needs investigation into the parent widget hierarchy and Flame viewport configurations.

## Performance
- (None currently, Phase 2 optimization addressed initial lag)
