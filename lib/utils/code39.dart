import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

const Map<String, String> _code39Map = {
  '0': 'nnnwwnwnn',
  '1': 'wnnwnnnnw',
  '2': 'nnwwnnnnw',
  '3': 'wnwwnnnnn',
  '4': 'nnnwwnnnw',
  '5': 'wnnwwnnnn',
  '6': 'nnwwwnnnn',
  '7': 'nnnwnnwnw',
  '8': 'wnnwnnwnn',
  '9': 'nnwwnnwnn',
  'A': 'wnnnnwnnw',
  'B': 'nnwnnwnnw',
  'C': 'wnwnnwnnn',
  'D': 'nnnnwwnnw',
  'E': 'wnnnwwnnn',
  'F': 'nnwnwwnnn',
  'G': 'nnnnnwwnw',
  'H': 'wnnnnwwnn',
  'I': 'nnwnnwwnn',
  'J': 'nnnnwwwnn',
  'K': 'wnnnnnnww',
  'L': 'nnwnnnnww',
  'M': 'wnwnnnnwn',
  'N': 'nnnnwnnww',
  'O': 'wnnnwnnwn',
  'P': 'nnwnwnnwn',
  'Q': 'nnnnnnwww',
  'R': 'wnnnnnwwn',
  'S': 'nnwnnnwwn',
  'T': 'nnnnwnwwn',
  'U': 'wwnnnnnnw',
  'V': 'nwwnnnnnw',
  'W': 'wwwnnnnnn',
  'X': 'nwnnwnnnw',
  'Y': 'wwnnwnnnn',
  'Z': 'nwwnwnnnn',
  '-': 'nwnnnnwnw',
  '*': 'nwnnwnwnn',
};

class Code39Metrics {
  final String cleanCode;
  final String fullCode;
  final double totalBarsWidth;
  final double canvasWidth;
  final double canvasHeight;

  const Code39Metrics({
    required this.cleanCode,
    required this.fullCode,
    required this.totalBarsWidth,
    required this.canvasWidth,
    required this.canvasHeight,
  });

  factory Code39Metrics.compute(String rawCode) {
    final cleanCode =
        rawCode.toUpperCase().replaceAll(RegExp(r'[^0-9A-Z\-]'), '');
    final fullCode = '*$cleanCode*';
    const double narrowWidth = 2;
    const double wideWidth = 5;
    const double quietZone = 24;
    double totalBarsWidth = 0;

    for (int i = 0; i < fullCode.length; i++) {
      final pattern = _code39Map[fullCode[i]] ?? _code39Map['-']!;
      for (int j = 0; j < pattern.length; j++) {
        totalBarsWidth += pattern[j] == 'w' ? wideWidth : narrowWidth;
      }
      if (i < fullCode.length - 1) {
        totalBarsWidth += narrowWidth;
      }
    }

    final canvasWidth = max(360.0, totalBarsWidth + quietZone * 2);
    return Code39Metrics(
      cleanCode: cleanCode,
      fullCode: fullCode,
      totalBarsWidth: totalBarsWidth,
      canvasWidth: canvasWidth,
      canvasHeight: 165,
    );
  }
}

void paintCode39Barcode(
  Canvas canvas,
  Code39Metrics metrics,
  String menuName,
) {
  final w = metrics.canvasWidth;
  final h = metrics.canvasHeight;

  canvas.drawRect(
    Rect.fromLTWH(0, 0, w, h),
    Paint()..color = const Color(0xFFFFFFFF),
  );

  final headerPainter = TextPainter(
    text: TextSpan(
      text: 'VOUCHER MENU: ${menuName.toUpperCase()}',
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
  )..layout(maxWidth: w - 16);

  headerPainter.paint(
    canvas,
    Offset((w - headerPainter.width) / 2, 10),
  );

  const double narrowWidth = 2;
  const double wideWidth = 5;
  final startX = (w - metrics.totalBarsWidth) / 2;
  const double barTop = 36;
  const double barHeight = 92;
  double currentX = startX;
  final barPaint = Paint()..color = const Color(0xFF000000);

  for (int i = 0; i < metrics.fullCode.length; i++) {
    final pattern = _code39Map[metrics.fullCode[i]] ?? _code39Map['-']!;
    for (int j = 0; j < pattern.length; j++) {
      final isBar = j % 2 == 0;
      final bw = pattern[j] == 'w' ? wideWidth : narrowWidth;
      if (isBar) {
        canvas.drawRect(
          Rect.fromLTWH(currentX, barTop, bw, barHeight),
          barPaint,
        );
      }
      currentX += bw;
    }
    currentX += narrowWidth;
  }

  final footerPainter = TextPainter(
    text: TextSpan(
      text: metrics.cleanCode,
      style: const TextStyle(
        color: Color(0xFF1E293B),
        fontSize: 15,
        fontWeight: FontWeight.bold,
        fontFamily: 'monospace',
      ),
    ),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
  )..layout(maxWidth: w - 16);

  footerPainter.paint(
    canvas,
    Offset((w - footerPainter.width) / 2, barTop + barHeight + 8),
  );
}

class Code39BarcodePainter extends CustomPainter {
  final String rawCode;
  final String menuName;

  Code39BarcodePainter({
    required this.rawCode,
    required this.menuName,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final metrics = Code39Metrics.compute(rawCode);
    canvas.save();
    final scaleX = size.width / metrics.canvasWidth;
    final scaleY = size.height / metrics.canvasHeight;
    final scale = min(scaleX, scaleY);
    final dx = (size.width - metrics.canvasWidth * scale) / 2;
    final dy = (size.height - metrics.canvasHeight * scale) / 2;
    canvas.translate(dx, dy);
    canvas.scale(scale);
    paintCode39Barcode(canvas, metrics, menuName);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant Code39BarcodePainter oldDelegate) {
    return oldDelegate.rawCode != rawCode || oldDelegate.menuName != menuName;
  }
}

Future<Uint8List?> renderCode39PngBytes(String rawCode, String menuName) async {
  final metrics = Code39Metrics.compute(rawCode);
  const double scale = 2.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.scale(scale);
  paintCode39Barcode(canvas, metrics, menuName);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (metrics.canvasWidth * scale).ceil(),
    (metrics.canvasHeight * scale).ceil(),
  );
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return byteData?.buffer.asUint8List();
}
