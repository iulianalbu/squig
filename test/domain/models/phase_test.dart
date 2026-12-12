import 'package:flutter_test/flutter_test.dart';
import 'package:squig/domain/models/phase.dart';

void main() {
  test('Levels map to phases of 15', () {
    expect(Phase.ofLevel(1), const Phase(0));
    expect(Phase.ofLevel(15), const Phase(0));
    expect(Phase.ofLevel(16), const Phase(1));
    expect(const Phase(1).firstLevel, 16);
    expect(const Phase(1).lastLevel, 30);
  });

  test('Labels and names', () {
    expect(const Phase(0).label, 'Phase One');
    expect(const Phase(0).name, 'Synchronicity');
    expect(const Phase(10).label, 'Phase 11');
    expect(const Phase(6).name, const Phase(0).name);
  });
}
