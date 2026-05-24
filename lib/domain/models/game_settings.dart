import 'package:equatable/equatable.dart';

class GameSettings extends Equatable {
  final double blockSpeed;
  final double blockScale;
  final double snapTolerance;
  final bool showGhostGrid;

  const GameSettings({
    this.blockSpeed = 100.0,
    this.blockScale = 1.0,
    this.snapTolerance = 30.0,
    this.showGhostGrid = true,
  });

  @override
  List<Object?> get props => [blockSpeed, blockScale, snapTolerance, showGhostGrid];

  GameSettings copyWith({
    double? blockSpeed,
    double? blockScale,
    double? snapTolerance,
    bool? showGhostGrid,
  }) {
    return GameSettings(
      blockSpeed: blockSpeed ?? this.blockSpeed,
      blockScale: blockScale ?? this.blockScale,
      snapTolerance: snapTolerance ?? this.snapTolerance,
      showGhostGrid: showGhostGrid ?? this.showGhostGrid,
    );
  }
}
