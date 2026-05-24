import 'package:flame_audio/flame_audio.dart';

class AudioService {
  static Future<void> init() async {
    await FlameAudio.audioCache.loadAll([
      'slide.mp3',
      'shuffle_thud.mp3',
      'victory.mp3',
      'fly_in.mp3',
    ]);
  }

  static void playSlide() {
    FlameAudio.play('slide.mp3', volume: 0.5);
  }

  static void playShuffleThud() {
    FlameAudio.play('shuffle_thud.mp3', volume: 0.8);
  }

  static void playVictory() {
    FlameAudio.play('victory.mp3', volume: 0.7);
  }

  static void playFlyIn() {
    FlameAudio.play('fly_in.mp3', volume: 0.4);
  }
}
