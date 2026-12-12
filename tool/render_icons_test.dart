// Renders the launcher icon PNGs from SquigLogoPainter.
// Run: flutter test tool/render_icons_test.dart && dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:squig/core/presentation/squig_logo.dart';

Future<void> _render(String path, {required double logo, Color? background, double size = 1024}) async {
  final rec = PictureRecorder();
  final canvas = Canvas(rec);
  if (background != null) canvas.drawColor(background, BlendMode.src);
  canvas.translate((size - logo) / 2, (size - logo) / 2);
  SquigLogoPainter(color: const Color(0xFF00DDDD)).paint(canvas, Size.square(logo));
  final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
  final png = await img.toByteData(format: ImageByteFormat.png);
  File(path).writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  test('render icons', () async {
    await _render('assets/icon.png', logo: 760, background: const Color(0xFF000000));
    // Android adaptive: flutter_launcher_icons insets the foreground by 16%, so draw it large.
    await _render('assets/icon_foreground.png', logo: 760);
  });
}
