import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/onboarding_ramp.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Step 4 ("Compare") of slide 2: your answer vs. your circle, then the vote
/// breakdown. Laid out on a fixed canvas and scaled down to fit.
class CompareStepCard extends StatelessWidget {
  const CompareStepCard({super.key, this.t = 1});

  /// Progress through the 5s step: the vote bars fill one by one, then the
  /// "Plot twist." sticker lands.
  final double t;

  static const _canvasWidth = 330.0;
  static const _canvasHeight = 400.0;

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
            Positioned(left: 0, right: 0, top: 40, child: _versusPanel()),
            Positioned(
              left: 0,
              right: 0,
              top: 4,
              child: Center(
                child: CustomPaint(
                  // Painted first, so the confetti flies out from behind the
                  // sticker. It starts once the sticker is fully visible.
                  painter: _StickerConfettiPainter(ramp(t, 0.82, 1.08)),
                  child: Opacity(
                    opacity: ramp(t, 0.75, 0.82),
                    child: const AppVerdictSticker.plotTwist(),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 220,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'How they answered',
                        style: TextStyle(
                          color: YakkuPalette.Ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Tap to see why',
                        style: TextStyle(
                          color: YakkuPalette.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _VoteRow(
                    label: 'Chaotic',
                    percent: 63,
                    comments: 5,
                    highlighted: true,
                    fill: ramp(t, 0.12, 0.35),
                    beat: _beat(t, 0.35),
                  ),
                  const SizedBox(height: 8),
                  _VoteRow(
                    label: 'Fully chill',
                    percent: 22,
                    comments: 2,
                    isYou: true,
                    fill: ramp(t, 0.35, 0.5),
                    beat: _beat(t, 0.5),
                  ),
                  const SizedBox(height: 8),
                  _VoteRow(
                    label: 'Both, honestly',
                    percent: 15,
                    comments: 1,
                    fill: ramp(t, 0.5, 0.62),
                    beat: _beat(t, 0.62),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Scale of a stat that starts beating at [start]: two quick pulses, like a
  /// heartbeat, over about half a second.
  static double _beat(double t, double start) {
    final p = ramp(t, start, start + 0.18);
    return 1 +
        0.35 * math.sin(math.pi * ramp(p, 0, 0.5)) +
        0.25 * math.sin(math.pi * ramp(p, 0.5, 1));
  }

  Widget _versusPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: YakkuPalette.Ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: _VersusTile(
                        color: YakkuPalette.primaryBright,
                        title: 'You',
                        titleColor: YakkuPalette.Ink,
                        answer: 'Fully chill',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _VersusTile(
                        color: YakkuPalette.white,
                        title: 'Your circle',
                        titleColor: YakkuPalette.textSecondary,
                        answer: 'Chaotic',
                        percent: '63%',
                        // Shows and beats with the Chaotic bar, the same stat.
                        showPercent: t >= 0.35,
                        percentScale: _beat(t, 0.35),
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: YakkuPalette.Ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: YakkuPalette.white, width: 2),
                  ),
                  child: const Text(
                    'vs',
                    style: TextStyle(
                      color: YakkuPalette.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'You said fully chill. They said chaotic.',
            style: TextStyle(
              color: YakkuPalette.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _VersusTile extends StatelessWidget {
  const _VersusTile({
    required this.color,
    required this.title,
    required this.titleColor,
    required this.answer,
    this.percent,
    this.showPercent = true,
    this.percentScale = 1,
  });

  final Color color;
  final String title;
  final Color titleColor;
  final String answer;
  final String? percent;
  final bool showPercent;
  final double percentScale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (percent != null)
                Opacity(
                  opacity: showPercent ? 1 : 0,
                  child: Transform.scale(
                    scale: percentScale,
                    child: Text(
                      percent!,
                      style: AppTextStyles.brand(
                        fontSize: 18,
                        color: YakkuPalette.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Text(answer, style: AppTextStyles.brand(fontSize: 22)),
        ],
      ),
    );
  }
}

class _VoteRow extends StatelessWidget {
  const _VoteRow({
    required this.label,
    required this.percent,
    required this.comments,
    this.highlighted = false,
    this.isYou = false,
    this.fill = 1,
    this.beat = 1,
  });

  /// 0..1: how far the bar has filled. The percentage and comment badge show
  /// once it is full.
  final double fill;

  /// Scale of the percentage while it beats.
  final double beat;

  final String label;
  final int percent;
  final int comments;
  final bool highlighted;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: YakkuPalette.shadowInk08,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      // Border is painted over the fill bar so the bar can't cover or clip it.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? YakkuPalette.primary : YakkuPalette.roseBorder,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percent / 100 * fill,
              child: ColoredBox(
                color: highlighted ? YakkuPalette.Blush : YakkuPalette.hairline,
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: YakkuPalette.Ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (isYou) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: YakkuPalette.primary),
                      ),
                      child: const Text(
                        'You',
                        style: TextStyle(
                          color: YakkuPalette.primary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (fill >= 1)
                    Transform.scale(
                      scale: beat,
                      child: Text(
                        '$percent%',
                        style: AppTextStyles.brand(fontSize: 18),
                      ),
                    ),
                  const SizedBox(width: 8),
                  if (fill >= 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: YakkuPalette.pinkMist,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: YakkuPalette.pinkWash),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FaIcon(
                            FontAwesomeIcons.comment,
                            size: 14,
                            color: YakkuPalette.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$comments',
                            style: const TextStyle(
                              color: YakkuPalette.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One burst of confetti from the middle of the sticker it is painted behind.
/// The pieces fly past its edges, drop a little and fade.
class _StickerConfettiPainter extends CustomPainter {
  const _StickerConfettiPainter(this.progress);

  /// 0..1 over the burst.
  final double progress;

  static const _count = 46;

  /// How far past the sticker's edge the furthest piece flies.
  static const _reach = 70.0;

  static const _colors = [
    YakkuPalette.primary,
    YakkuPalette.Gold,
    YakkuPalette.Blush,
    YakkuPalette.skyBlue,
    YakkuPalette.mintBright,
    YakkuPalette.violetTint,
    YakkuPalette.peach,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    // The same seed every frame, so each piece keeps its own path.
    final random = math.Random(7);
    final out = Curves.easeOutCubic.transform(progress);
    final opacity = 1 - ramp(progress, 0.6, 1);
    final paint = Paint();

    for (var i = 0; i < _count; i++) {
      // Evenly round the circle, nudged so it does not look like a ring.
      final angle = (i + random.nextDouble()) / _count * 2 * math.pi;
      final extra = 10 + random.nextDouble() * _reach;
      final spin = (random.nextDouble() - 0.5) * 12;
      final side = 5 + random.nextDouble() * 5;

      final x = math.cos(angle) * (size.width / 2 + extra) * out;
      final y =
          math.sin(angle) * (size.height / 2 + extra) * out +
          45 * progress * progress;

      paint.color = _colors[i % _colors.length].withValues(alpha: opacity);
      canvas.save();
      canvas.translate(size.width / 2 + x, size.height / 2 + y);
      canvas.rotate(spin * progress);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: side, height: side * 0.55),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StickerConfettiPainter old) => old.progress != progress;
}
