import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/features/game/presentation/moving_background.dart';
import 'package:squig/features/generation/application/level_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MovingBackground background() =>
      MovingBackground(puzzleSize: Vector2.all(900), levelSpec: LevelEngine.generate(1));

  test('dispose frees the pattern image', () async {
    final bg = background();
    await bg.onLoad();
    expect(bg.cachedImage, isNotNull);

    bg.dispose();
    expect(bg.cachedImage, isNull);
  });

  test('dispose before the image lands leaves no image', () async {
    final bg = background();
    final loading = bg.onLoad();
    bg.dispose();
    await loading;
    expect(bg.cachedImage, isNull);
  });
}
