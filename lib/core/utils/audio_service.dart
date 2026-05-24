import 'package:flame_audio/flame_audio.dart';

class AudioService {
  static AudioPlayer? _currentAmbient;

  static Future<void> init() async {
    await FlameAudio.audioCache.loadAll([
      'slide.mp3',
      'shuffle_thud.mp3',
      'victory.mp3',
      // Ambient loops
      'ambient_classic.mp3',
      'ambient_cyber.mp3',
      'ambient_neon.mp3',
      'ambient_ocean.mp3',
      'ambient_jungle.mp3',
      'ambient_desert.mp3',
    ]);
  }

  static void playSlide() {
    FlameAudio.play('slide.mp3', volume: 0.4);
  }

  static void playShuffleThud() {
    FlameAudio.play('shuffle_thud.mp3', volume: 0.7);
  }

  static void playVictory() {
    FlameAudio.play('victory.mp3', volume: 0.6);
  }

  static Future<void> startAmbient(String themeName) async {
    await stopAmbient();
    final fileName = 'ambient_$themeName.mp3';
    try {
      _currentAmbient = await FlameAudio.loopLongAudio(fileName, volume: 0.25);
    } catch (_) {
      // Audio file might not exist yet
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
