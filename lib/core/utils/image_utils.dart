import 'dart:ui';
import 'package:material_ui/material_ui.dart' show Colors, TextPainter, TextSpan, TextStyle, TextDirection;

class ImageUtils {
  static Future<Image> generateTestImage({
    required double width,
    required double height,
    required int rows,
    required int cols,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint();

    // Fill background
    paint.color = Colors.blueGrey;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), paint);

    // Draw some patterns to distinguish pieces
    final cellWidth = width / cols;
    final cellHeight = height / rows;

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        paint.color = ((i + j) % 2 == 0) ? Colors.blue : Colors.lightBlue;
        canvas.drawRect(
          Rect.fromLTWH(j * cellWidth, i * cellHeight, cellWidth, cellHeight),
          paint,
        );
        
        // Draw some text or number
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${i * cols + j}',
            style: TextStyle(color: Colors.white, fontSize: 40),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            j * cellWidth + (cellWidth - textPainter.width) / 2,
            i * cellHeight + (cellHeight - textPainter.height) / 2,
          ),
        );
      }
    }

    final picture = recorder.endRecording();
    return await picture.toImage(width.toInt(), height.toInt());
  }
}
