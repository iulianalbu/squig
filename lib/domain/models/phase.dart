/// Levels are grouped into phases of [levelsPerPhase]; phases go on forever,
/// names cycle after the list runs out.
class Phase {
  static const int levelsPerPhase = 15;
  static const _names = [
    'Synchronicity',
    'Divergence',
    'Interference',
    'Convergence',
    'Transcendence',
    'Continuum',
  ];
  static const _numbers = [
    'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten',
  ];

  /// 0-based.
  final int index;
  const Phase(this.index);

  static Phase ofLevel(int level) => Phase((level - 1) ~/ levelsPerPhase);

  int get number => index + 1;
  String get name => _names[index % _names.length];
  String get label => 'Phase ${index < _numbers.length ? _numbers[index] : number}';
  int get firstLevel => index * levelsPerPhase + 1;
  int get lastLevel => firstLevel + levelsPerPhase - 1;

  @override
  bool operator ==(Object other) => other is Phase && other.index == index;
  @override
  int get hashCode => index.hashCode;
}
