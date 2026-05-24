import 'package:equatable/equatable.dart';

class PieceSpec extends Equatable {
  final int index;
  final int homeRow;
  final int homeCol;
  final String? clipPathSvg; // SVG path data for the mask
  final String? assetPath;   // Path to the saved piece image

  const PieceSpec({
    required this.index,
    required this.homeRow,
    required this.homeCol,
    this.clipPathSvg,
    this.assetPath,
  });

  @override
  List<Object?> get props => [index, homeRow, homeCol, clipPathSvg, assetPath];
}
