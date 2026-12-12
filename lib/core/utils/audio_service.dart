import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

/// Generative sound: every sound is a note of D major pentatonic (B minor for
/// minor themes), so any combination stays consonant.
/// Assets come from tool/gen_audio.py. SoLoud loops sample-accurately; the
/// audioplayers loop (seek to 0 at end of file) left an audible gap.
class AudioService {
  static const int noteCount = 16;
  static const _themes = ['classic', 'cyber', 'neon', 'ocean', 'jungle', 'desert'];
  static final Map<String, AudioSource> _sources = {};
  static SoundHandle? _ambient;
  /// Theme of the running game's drone, kept while music is muted so it can resume.
  static String? _ambientTheme;
  static bool _musicEnabled = true;

  /// Sound Effects setting: notes, snaps, thud, resolve, fail.
  static bool sfxEnabled = true;

  /// Ambient Music setting; toggling it mid-game fades the drone out or back in.
  static set musicEnabled(bool on) {
    if (_musicEnabled == on) return;
    _musicEnabled = on;
    on ? _fadeInAmbient() : _fadeOutAmbient();
  }

  static String _note(int i) =>
      'note_${i.clamp(0, noteCount - 1).toString().padLeft(2, '0')}.wav';

  static Future<void> init() async {
    await SoLoud.instance.init();
    Future<void> load(String file, LoadMode mode) async =>
        _sources[file] = await SoLoud.instance.loadAsset('assets/audio/$file', mode: mode);
    await Future.wait([
      for (var i = 0; i < noteCount; i++) load(_note(i), LoadMode.memory),
      load('shuffle_thud.wav', LoadMode.memory),
      // Long looping drones stream from disk instead of sitting decoded in RAM.
      for (final t in _themes) load('ambient_$t.wav', LoadMode.disk),
    ]);
  }

  static bool isMinorTheme(String theme) => theme == 'ocean' || theme == 'jungle';

  /// Pitch rises with a piece's home row + column: top-left lowest, bottom-right highest.
  static int noteFor({required int homeIndex, required int cols, required bool minor}) =>
      (minor ? 0 : 1) + homeIndex ~/ cols + homeIndex % cols;

  /// Audio is decoration: an unloaded sound (tests, failed init) is just silent.
  static SoundHandle? _play(String file, double volume, {bool looping = false}) {
    final source = _sources[file];
    if (source == null || (!looping && !sfxEnabled)) return null;
    return SoLoud.instance.play(source, volume: volume, looping: looping);
  }

  static void playNote(int note, {double volume = 0.35}) => _play(_note(note), volume);

  /// A piece landed in its home slot: its note plus the next chord tone up.
  static void playSnap(int note) {
    playNote(note, volume: 0.6);
    playNote(note + 2, volume: 0.35);
  }

  static void playShuffleThud() => _play('shuffle_thud.wav', 0.8);

  /// Rising arpeggio from [root] through two octaves of the scale.
  static void playResolve(int root) {
    for (var i = 0; i <= 10; i += 2) {
      Future.delayed(Duration(milliseconds: 70 * i), () => playNote(root + i, volume: 0.5));
    }
  }

  /// Falling minor third at the bottom of the range.
  static void playFail() {
    playNote(2, volume: 0.5);
    Future.delayed(const Duration(milliseconds: 220), () => playNote(0, volume: 0.5));
  }

  static const _ambientFade = Duration(seconds: 1);

  /// Whoever started the current drone; see [stopAmbient].
  static Object? _ambientOwner;

  @visibleForTesting
  static String? get ambientTheme => _ambientTheme;

  /// Fades the theme drone in; the previous one fades out underneath it.
  static void startAmbient(String themeName, {Object? owner}) {
    _fadeOutAmbient();
    _ambientTheme = themeName;
    _ambientOwner = owner;
    _fadeInAmbient();
  }

  /// With [owner], only stops a drone that owner started: a replaced level is
  /// torn down after its successor has already started its own drone.
  static void stopAmbient({Object? owner}) {
    if (owner != null && !identical(owner, _ambientOwner)) return;
    _ambientTheme = null;
    _ambientOwner = null;
    _fadeOutAmbient();
  }

  static void _fadeInAmbient() {
    if (!_musicEnabled || _ambientTheme == null || _ambient != null) return;
    _ambient = _play('ambient_$_ambientTheme.wav', 0, looping: true);
    if (_ambient != null) SoLoud.instance.fadeVolume(_ambient!, 0.25, _ambientFade);
  }

  static void _fadeOutAmbient() {
    final handle = _ambient;
    if (handle == null) return;
    _ambient = null;
    if (_ambientPaused) {
      // A paused voice never advances its fader or scheduled stop.
      SoLoud.instance.stop(handle);
      return;
    }
    SoLoud.instance.fadeVolume(handle, 0, _ambientFade);
    SoLoud.instance.scheduleStop(handle, _ambientFade);
  }

  /// App hidden: freeze the drone in place; [resumeAmbient] continues it.
  /// Music off means no drone handle, so both are no-ops then.
  static void pauseAmbient() => _setAmbientPaused(true);

  static void resumeAmbient() => _setAmbientPaused(false);

  static bool _ambientPaused = false;

  static void _setAmbientPaused(bool paused) {
    _ambientPaused = paused;
    final handle = _ambient;
    if (handle == null) return;
    try {
      SoLoud.instance.setPause(handle, paused);
    } catch (e) {
      debugPrint('Ambient pause failed: $e'); // voice already gone; nothing to pause
    }
  }

  // Adjust volume based on progress (0.0 to 1.0)
  static void updateAmbientIntensity(double progress) {
    if (_ambient != null) {
      SoLoud.instance.setVolume(_ambient!, 0.2 + (progress * 0.2)); // Scale from 0.2 to 0.4
    }
  }
}
