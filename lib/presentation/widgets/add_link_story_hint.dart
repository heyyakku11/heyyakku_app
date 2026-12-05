import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// Tells the person sharing a story where to drop the link.
class AddLinkStoryHint extends StatelessWidget {
  const AddLinkStoryHint({super.key});

  static const Color _red = Color(0xFFE10600);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: YakkuPalette.shadowInk10,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '!! ADD YOUR LINK !!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _red,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              height: 1.1,
            ),
          ),
          SizedBox(height: 6),
          _Steps(),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: YakkuPalette.Ink,
      fontSize: 10,
      fontWeight: FontWeight.w800,
      height: 1,
    );
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Find on top', style: style),
        _Chevron(),
        _StickerFace(),
        _Chevron(),
        _LinkChip(),
        _Chevron(),
        Text('Paste', style: style),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 5),
      child: Text(
        '>',
        style: TextStyle(
          color: YakkuPalette.Ink,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

/// Instagram's story sticker button: a rounded square, a smile, and a peeled
/// corner, drawn in the same ink as the step text.
class _StickerFace extends StatelessWidget {
  const _StickerFace();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 16,
      height: 16,
      child: CustomPaint(painter: _StickerIconPainter()),
    );
  }
}

class _StickerIconPainter extends CustomPainter {
  const _StickerIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = YakkuPalette.Ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = YakkuPalette.Ink
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final radius = w * 0.28;
    final peel = w * 0.34;

    final body = Path()
      ..moveTo(radius, 0)
      ..lineTo(w - peel, 0)
      ..quadraticBezierTo(w - peel * 0.45, peel * 0.2, w, peel)
      ..lineTo(w, h - radius)
      ..arcToPoint(
        Offset(w - radius, h),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(radius, h)
      ..arcToPoint(
        Offset(0, h - radius),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(0, radius)
      ..arcToPoint(
        Offset(radius, 0),
        radius: Radius.circular(radius),
        clockwise: true,
      );
    canvas.drawPath(body, stroke);
    canvas.drawLine(Offset(w - peel + 0.4, 0.6), Offset(w - 0.4, peel - 0.2), stroke);

    canvas.drawCircle(Offset(w * 0.36, h * 0.44), w * 0.055, fill);
    canvas.drawCircle(Offset(w * 0.64, h * 0.44), w * 0.055, fill);

    final smile = Path()
      ..moveTo(w * 0.32, h * 0.58)
      ..quadraticBezierTo(w * 0.5, h * 0.8, w * 0.68, h * 0.58);
    canvas.drawPath(smile, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Instagram's link sticker, shown as the step after the sticker button.
class _LinkChip extends StatelessWidget {
  const _LinkChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: YakkuPalette.Ink, width: 1.3),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.link_rounded, size: 12, color: YakkuPalette.Ink),
          SizedBox(width: 2),
          Text(
            'LINK',
            style: TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              height: 1,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

