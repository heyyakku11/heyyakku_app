import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/onboarding_ramp.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Step 3 ("Share") of slide 2: the poll card, a Share button and the three
/// share targets. Laid out on a fixed canvas and scaled down to fit.
class ShareStepCard extends StatelessWidget {
  const ShareStepCard({super.key, this.t = 1});

  /// Progress through the 5s step: the Share button lands first, then the
  /// Instagram, WhatsApp and Snapchat tiles pop in one after another.
  final double t;

  static const _canvasWidth = 330.0;
  static const _canvasHeight = 440.0;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: _canvasWidth,
        height: _canvasHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 10,
              child: Center(
                child: Transform.rotate(angle: -0.04, child: _miniCard()),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 280,
              child: Center(
                child: Opacity(
                  opacity: ramp(t, 0.08, 0.2),
                  child: Container(
                    width: 190,
                    height: AppButtonMetrics.height,
                    alignment: Alignment.center,
                    decoration: AppBorderStyles.decoration(
                      fill: YakkuPalette.primary,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.ios_share_rounded,
                          size: 22,
                          color: YakkuPalette.white,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Share',
                          // Same Bricolage brand face as Guess tab title.
                          style: AppTextStyles.brand(
                            fontSize: 22,

                            color: YakkuPalette.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 340,
              width: _canvasWidth,
              height: 40,
              child: CustomPaint(
                painter: _ShareArrowsPainter(
                  ramp(t, 0.3, 0.4),
                  ramp(t, 0.45, 0.55),
                  ramp(t, 0.6, 0.7),
                ),
              ),
            ),
            Positioned(
              left: 32,
              top: 380,
              child: _Pop(
                value: ramp(t, 0.3, 0.42),
                child: const _ShareTile(
                  angle: -0.14,
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [
                      YakkuPalette.instagramOrange,
                      YakkuPalette.instagramPink,
                      YakkuPalette.instagramPurple,
                    ],
                  ),
                  icon: FontAwesomeIcons.instagram,
                  iconColor: YakkuPalette.white,
                ),
              ),
            ),
            Positioned(
              left: 134,
              top: 380,
              child: _Pop(
                value: ramp(t, 0.45, 0.57),
                child: const _ShareTile(
                  angle: 0.03,
                  color: YakkuPalette.whatsappGreen,
                  icon: FontAwesomeIcons.whatsapp,
                  iconColor: YakkuPalette.white,
                ),
              ),
            ),
            Positioned(
              left: 236,
              top: 380,
              child: _Pop(
                value: ramp(t, 0.6, 0.72),
                child: const _ShareTile(
                  angle: 0.14,
                  color: YakkuPalette.snapchatYellow,
                  icon: FontAwesomeIcons.snapchat,
                  iconColor: YakkuPalette.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniCard() {
    return Container(
      width: 230,
      height: 230,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: YakkuPalette.accentPurple,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: YakkuPalette.Ink, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: YakkuPalette.shadowInk10,
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Yakku.', style: AppTextStyles.brand(fontSize: 18)),
              const Text(
                'Vibe Check',
                style: TextStyle(
                  color: YakkuPalette.Ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Am I chill or chaotic?',
            style: AppTextStyles.cardQuestion(fontSize: 22),
          ),
          const SizedBox(height: 10),
          for (final label in const [
            'Fully chill',
            'Chaotic',
            'Both, honestly',
          ]) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: YakkuPalette.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              // Options are blurred: the recipient can't peek before answering.
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: YakkuPalette.Ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Text(
                  "Tap to answer. They\nwon't know it was you.",
                  style: TextStyle(
                    color: YakkuPalette.Ink,
                    fontSize: 10,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Transform.rotate(
                angle: 0.07,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: YakkuPalette.white,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: YakkuPalette.Ink, width: 1),
                    boxShadow: const [
                      BoxShadow(color: YakkuPalette.Ink, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Text(
                    "What's my\naura?",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.stickerSmall.copyWith(
                      color: YakkuPalette.purpleInk,
                      fontSize: 12,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Scales and fades [child] in as [value] goes 0..1.
class _Pop extends StatelessWidget {
  const _Pop({required this.value, required this.child});

  final double value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: value,
      child: Transform.scale(
        scale: 0.6 + 0.4 * Curves.easeOutBack.transform(value),
        child: child,
      ),
    );
  }
}

class _ShareTile extends StatelessWidget {
  const _ShareTile({
    required this.angle,
    required this.icon,
    required this.iconColor,
    this.color,
    this.gradient,
  });

  final double angle;
  final FaIconData icon;
  final Color iconColor;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 55,
        height: 55,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppRadii.field),
          border: AppBorderStyles.border(),
          boxShadow: AppBorderStyles.shadow(),
        ),
        child: FaIcon(icon, size: 30, color: iconColor),
      ),
    );
  }
}

class _ShareArrowsPainter extends CustomPainter {
  const _ShareArrowsPainter(this.left, this.centre, this.right);

  /// 0..1 draw progress of each arrow.
  final double left;
  final double centre;
  final double right;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = YakkuPalette.Ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final h = size.height;
    final mid = size.width / 2;
    // Left and right arcs leave the button sideways, then curve down onto the
    // tiles; the centre arrow goes straight down.
    const startInset = 60.0;
    final leftPath = Path()
      ..moveTo(mid - startInset, 0)
      ..cubicTo(mid - startInset - 40, 0, 62, h * 0.25, 62, h - 4);
    final centrePath = Path()
      ..moveTo(mid, 0)
      ..lineTo(mid, h - 4);
    final rightPath = Path()
      ..moveTo(mid + startInset, 0)
      ..cubicTo(
        mid + startInset + 40,
        0,
        size.width - 62,
        h * 0.25,
        size.width - 62,
        h - 4,
      );

    final arrows = [
      (leftPath, left, 62.0),
      (centrePath, centre, mid),
      (rightPath, right, size.width - 62),
    ];
    for (final (path, progress, x) in arrows) {
      if (progress <= 0) continue;
      // Draw the path partially, then the arrow head once it has arrived.
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
      }
      if (progress >= 1) {
        canvas.drawLine(Offset(x, h - 4), Offset(x - 6, h - 13), paint);
        canvas.drawLine(Offset(x, h - 4), Offset(x + 6, h - 13), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ShareArrowsPainter old) =>
      old.left != left || old.centre != centre || old.right != right;
}
