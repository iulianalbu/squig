import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/core/presentation/topological_background.dart';

Widget _bg({required bool reduceMotion}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: const TopologicalBackground(lineColor: Color(0xFF00DDDD)),
    );

void main() {
  testWidgets('Background drifts, and stops under Reduce Motion', (tester) async {
    await tester.pumpWidget(_bg(reduceMotion: false));
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await tester.pumpWidget(_bg(reduceMotion: true));
    expect(tester.binding.transientCallbackCount, 0);

    await tester.pumpWidget(_bg(reduceMotion: false));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
  });
}
