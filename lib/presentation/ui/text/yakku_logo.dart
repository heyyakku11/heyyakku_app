import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// The serif "Yakku." logo, with the intro animation built into it.
///
/// [progress] 0 is "Yakkü": two raspberry eyes on the u. As it runs to 1 the
/// right eye winks, the left eye slides into it to make one dot, and that dot
/// jumps off the u to become the full stop. 1 (the default) is the still logo.
class YakkuLogo extends StatelessWidget {
  const YakkuLogo({super.key, this.fontSize = 40, this.progress = 1});

  final double fontSize;
  final double progress;

  /// Marcellus measurements, as fractions of the font size.
  static const _width = 2.8;
  static const _height = 1.2;

  static Size sizeFor(double fontSize) =>
      Size(fontSize * _width, fontSize * _height);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yakku',
      child: CustomPaint(
        size: sizeFor(fontSize),
        painter: _LogoPainter(fontSize: fontSize, progress: progress),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.fontSize, required this.progress});

  final double fontSize;
  final double progress;

  // All in font sizes: x from the left edge, y above the baseline.
  static const _leftEye = Offset(2.16, 0.65);
  static const _rightEye = Offset(2.46, 0.65);
  static const _fullStop = Offset(2.70, 0.055);
  static const _dotRadius = 0.065;

  /// How far the merged dot rises when it jumps.
  static const _jumpHeight = 0.2;

  /// Marcellus has one weight only, so the letters are thickened with an
  /// outline this wide. Raise it for a bolder logo.
  static const _boldness = 0.022;

  static double _phase(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    // Baseline sits where the capitals look centred in the box.
    final baseline = size.height / 2 + fontSize * 0.35;
    final fill = Paint()..color = YakkuPalette.textPrimary;
    final outline = Paint()
      ..color = YakkuPalette.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = fontSize * _boldness
      ..strokeJoin = StrokeJoin.round;
    for (final brush in [fill, outline]) {
      final text = TextPainter(
        text: TextSpan(
          text: 'Yakku',
          style: TextStyle(
            fontFamily: 'Marcellus',
            fontSize: fontSize,
            foreground: brush,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(
          0,
          baseline -
              text.computeDistanceToActualBaseline(TextBaseline.alphabetic),
        ),
      );
      text.dispose();
    }

    final paint = Paint()..color = YakkuPalette.Raspberry;
    void dot(Offset at, {double width = 1, double height = 1}) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(at.dx * fontSize, baseline - at.dy * fontSize),
          width: _dotRadius * 2 * fontSize * width,
          height: _dotRadius * 2 * fontSize * height,
        ),
        paint,
      );
    }

    // The right eye winks once.
    final wink = math.sin(math.pi * _phase(progress, 0.06, 0.31));
    // The left eye then slides right into it, and the two become one dot.
    final merge = Curves.easeInCubic.transform(_phase(progress, 0.33, 0.58));
    if (merge < 1) {
      dot(Offset.lerp(_leftEye, _rightEye, merge)!);
    }

    // The merged dot swells for a moment, then jumps off the u to the right and
    // lands as the full stop with one small bounce.
    final swell = math.sin(math.pi * _phase(progress, 0.58, 0.72));
    final jump = _phase(progress, 0.7, 0.92);
    final bounce = math.sin(math.pi * _phase(progress, 0.92, 1));
    final scale = 1 + 0.35 * swell;
    dot(
      Offset(
        _rightEye.dx + (_fullStop.dx - _rightEye.dx) * jump,
        _rightEye.dy +
            (_fullStop.dy - _rightEye.dy) * jump * jump +
            _jumpHeight * 4 * jump * (1 - jump) +
            0.07 * bounce,
      ),
      width: scale,
      height: scale * (1 - 0.85 * wink),
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.progress != progress || old.fontSize != fontSize;
}
