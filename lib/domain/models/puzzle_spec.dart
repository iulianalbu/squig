import 'package:equatable/equatable.dart';
import 'package:squig/domain/models/piece_spec.dart';
import 'package:squig/domain/models/block_mask_spec.dart';

enum PuzzleSourceType { photo, procedural }

class PuzzleSource extends Equatable {
  final PuzzleSourceType type;
  final String? uri;

  const PuzzleSource({required this.type, this.uri});

  @override
  List<Object?> get props => [type, uri];
}

class PuzzleSpec extends Equatable {
  final String id;
  final String seed;
  final double width;
  final double height;
  final PuzzleSource source;
  final List<String> seamPaths; // SVG path strings for the squiggly lines
  final BlockMaskSpec blockMask;
  final List<PieceSpec> pieces;

  const PuzzleSpec({
    required this.id,
    required this.seed,
    required this.width,
    required this.height,
    required this.source,
    required this.seamPaths,
    required this.blockMask,
    required this.pieces,
  });

  @override
  List<Object?> get props => [
        id,
        seed,
        width,
        height,
        source,
        seamPaths,
        blockMask,
        pieces,
      ];
}
