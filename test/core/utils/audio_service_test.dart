import 'package:flutter_test/flutter_test.dart';
import 'package:squig/core/utils/audio_service.dart';

void main() {
  test('Note rises from top-left to bottom-right, minor keys start a note lower', () {
    expect(AudioService.noteFor(homeIndex: 0, cols: 3, minor: false), 1);
    expect(AudioService.noteFor(homeIndex: 0, cols: 3, minor: true), 0);
    expect(AudioService.noteFor(homeIndex: 8, cols: 3, minor: false), 5);
    // Same anti-diagonal shares a note.
    expect(AudioService.noteFor(homeIndex: 2, cols: 3, minor: false),
        AudioService.noteFor(homeIndex: 6, cols: 3, minor: false));
  });

  test('Largest grid stays inside the generated note range', () {
    expect(AudioService.noteFor(homeIndex: 24, cols: 5, minor: false),
        lessThan(AudioService.noteCount));
  });

  test('Only ocean and jungle are minor themes', () {
    expect(AudioService.isMinorTheme('ocean'), isTrue);
    expect(AudioService.isMinorTheme('jungle'), isTrue);
    expect(AudioService.isMinorTheme('classic'), isFalse);
  });

  test('Pausing and resuming with no drone playing is a no-op', () {
    AudioService.pauseAmbient();
    AudioService.resumeAmbient();
  });

  test("A replaced level's late stopAmbient does not stop its successor's drone", () {
    final oldLevel = Object(), newLevel = Object();
    AudioService.startAmbient('classic', owner: oldLevel);
    AudioService.startAmbient('cyber', owner: newLevel);
    AudioService.stopAmbient(owner: oldLevel);
    expect(AudioService.ambientTheme, 'cyber');
    AudioService.stopAmbient(owner: newLevel);
    expect(AudioService.ambientTheme, isNull);
    // Ownerless stop still stops anything.
    AudioService.startAmbient('neon', owner: newLevel);
    AudioService.stopAmbient();
    expect(AudioService.ambientTheme, isNull);
  });
}
