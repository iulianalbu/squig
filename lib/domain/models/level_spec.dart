import 'package:equatable/equatable.dart';

enum EdgeStyle { squiggly, angled, straight }

class LevelSpec extends Equatable {
  final int levelNumber;
  final int rows;
  final int cols;
  final int maxMoves;
  final double distortion;
  final double lineDensity;
  final EdgeStyle edgeStyle;
  final String seed;

  const LevelSpec({
    required this.levelNumber,
    required this.rows,
    required this.cols,
    required this.maxMoves,
    required this.distortion,
    required this.lineDensity,
    required this.edgeStyle,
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
        seed,
      ];
}
