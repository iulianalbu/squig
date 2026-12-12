import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/core/presentation/topological_background.dart';

void main() {
  testWidgets('Background paints and schedules no frames', (tester) async {
    await tester.pumpWidget(
      const TopologicalBackground(lineColor: Color(0xFF00DDDD)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(
      find.byType(CustomPaint),
      paints..circle()..circle()..circle(),
    );
  });
}
