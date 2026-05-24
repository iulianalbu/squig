import 'package:equatable/equatable.dart';

class BlockMaskSpec extends Equatable {
  final String? clipPathSvg; // SVG path data for the mask
  final String? assetPath;   // Path to an alpha asset if used instead of path
  final double width;
  final double height;

  const BlockMaskSpec({
    this.clipPathSvg,
    this.assetPath,
    required this.width,
    required this.height,
  });

  @override
  List<Object?> get props => [clipPathSvg, assetPath, width, height];
}
