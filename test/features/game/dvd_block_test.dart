import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/domain/models/level_glyph.dart';
import 'package:squig/features/game/presentation/dvd_block.dart';

void main() {
  test('DvdBlock stays inside bounds and bounces off walls', () {
    final block = DvdBlock(
      bounds: Vector2.all(900),
      color: const Color(0xFF00DDDD),
      glyph: LevelGlyph.oscillation,
      seed: 42,
    );
    final startVelocity = block.velocity.clone();
    var flippedX = false;
    var flippedY = false;

    for (var i = 0; i < 2000; i++) {
      block.update(1 / 60);
      expect(block.position.x, inInclusiveRange(0, 900 - block.size.x));
      expect(block.position.y, inInclusiveRange(0, 900 - block.size.y));
      flippedX |= block.velocity.x.sign != startVelocity.x.sign;
      flippedY |= block.velocity.y.sign != startVelocity.y.sign;
    }
    expect(flippedX && flippedY, isTrue);
  });
}
