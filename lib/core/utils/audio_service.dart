import 'dart:async';
import 'package:flame_audio/flame_audio.dart';

/// Generative sound: every sound is a note of D major pentatonic (B minor for
/// minor themes), so any combination stays consonant.
/// Assets come from tool/gen_audio.py.
class AudioService {
  static const int noteCount = 16;
  static const _themes = ['classic', 'cyber', 'neon', 'ocean', 'jungle', 'desert'];
  static AudioPlayer? _currentAmbient;

  static String _note(int i) =>
      'note_${i.clamp(0, noteCount - 1).toString().padLeft(2, '0')}.wav';

  static Future<void> init() => FlameAudio.audioCache.loadAll([
        for (var i = 0; i < noteCount; i++) _note(i),
        'shuffle_thud.wav',
        for (final t in _themes) 'ambient_$t.wav',
      ]);

  static bool isMinorTheme(String theme) => theme == 'ocean' || theme == 'jungle';

  /// Pitch rises with a piece's home row + column: top-left lowest, bottom-right highest.
  static int noteFor({required int homeIndex, required int cols, required bool minor}) =>
      (minor ? 0 : 1) + homeIndex ~/ cols + homeIndex % cols;

  static void _play(String file, double volume) {
    // Audio is decoration: never let a missing plugin or file surface as an error.
    unawaited(FlameAudio.play(file, volume: volume).then((_) {}, onError: (_) {}));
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

  static Future<void> startAmbient(String themeName) async {
    await stopAmbient();
    try {
      _currentAmbient = await FlameAudio.loopLongAudio('ambient_$themeName.wav', volume: 0.25);
    } catch (_) {
      // No audio plugin (tests) or missing file: play silently.
    }
  }

  static Future<void> stopAmbient() async {
    if (_currentAmbient != null) {
      await _currentAmbient!.stop();
      _currentAmbient = null;
    }
  }

  // Adjust volume based on progress (0.0 to 1.0)
  static void updateAmbientIntensity(double progress) {
    if (_currentAmbient != null) {
      _currentAmbient!.setVolume(0.2 + (progress * 0.2)); // Scale from 0.2 to 0.4
    }
  }
}
