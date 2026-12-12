# Squig

A calm tile-swap puzzle for Android and iOS, built with Flutter and Flame.

Each tile is a window onto one drifting topographic line pattern. Swap tiles until the lines join up.

- Endless levels in phases of 15; grids grow from 3x3 to 5x5, with locked tiles from level 8 and a boss glyph every 5th level.
- Move limits, hints, and a Zen mode with no limits.
- Procedural patterns and a pentatonic soundtrack, so every swap sounds in key.
- Reduce Motion support.

## Install

Download the APK from [Releases](https://github.com/iulianalbu/squig/releases) and open it on an Android phone (Android 7.0 or later). iOS builds are not published; build from source.

## Build

Requires Flutter 3.50 or later.

```bash
flutter pub get
flutter run
```

```bash
flutter build apk --release
```

```bash
flutter test
```

## Project layout

- `lib/app` routing and app shell
- `lib/core` shared widgets, audio, haptics
- `lib/domain` level and progress models
- `lib/features/game` the Flame game and game screen
- `lib/features/generation` level and pattern generation
- `lib/features/home` level select and settings
- `tool/gen_audio.py` regenerates `assets/audio/` (`python3 tool/gen_audio.py`)
- `tool/render_icons_test.dart` regenerates the app icon images (`flutter test tool/render_icons_test.dart && dart run flutter_launcher_icons`)

## Fonts

Inter and JetBrains Mono are bundled in `assets/google_fonts/` under the SIL Open Font License (see the `*-OFL.txt` files there).
