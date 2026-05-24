import 'dart:ui';
import 'package:equatable/equatable.dart';

enum EdgeStyle { squiggly, angled, straight }

class SquigTheme extends Equatable {
  final Color backgroundColor;
  final Color lineColor;

  const SquigTheme({
    required this.backgroundColor,
    required this.lineColor,
  });

  @override
  List<Object?> get props => [backgroundColor, lineColor];
}

class LevelSpec extends Equatable {
  final int levelNumber;
  final int rows;
  final int cols;
  final int maxMoves;
  final double distortion;
  final double lineDensity;
  final EdgeStyle edgeStyle;
  final SquigTheme theme;
  final String seed;

  const LevelSpec({
    required this.levelNumber,
    required this.rows,
    required this.cols,
    required this.maxMoves,
    required this.distortion,
    required this.lineDensity,
    required this.edgeStyle,
    required this.theme,
    required this.seed,
  });

  @override
  List<Object?> get props => [
        levelNumber,
        rows,
        cols,
        maxMoves,
        distortion,
        lineDensity,
        edgeStyle,
        theme,
        seed,
      ];
}
