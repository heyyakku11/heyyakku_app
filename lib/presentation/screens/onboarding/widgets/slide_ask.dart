import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/splash_overlay.dart';
import 'package:yakku/presentation/ui/ui.dart';

class SlideAsk extends StatefulWidget {
  const SlideAsk({super.key});

  @override
  State<SlideAsk> createState() => _SlideAskState();
}

class _SlideAskState extends State<SlideAsk>
    with SingleTickerProviderStateMixin {
  /// Same face as Yakku branding: Bricolage 800, −3.5% tracking.
  static final _headline = AppTextStyles.brand(fontSize: 46);

  /// Deals the replies out of the asked card. Runs once, when first seen.
  late final AnimationController _deal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  /// Marks the asked card, where the replies start from.
  final _askedKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _deal.value = 1;
    } else if (!SplashCover.of(context) && _deal.isDismissed) {
      _deal.forward();
    }
  }

  @override
  void dispose() {
    _deal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AskedCard(key: _askedKey),
        Expanded(
          child: _AskPreview(deal: _deal, origin: _askedKey),
        ),
        const SizedBox(height: 20),
        Text.rich(
          TextSpan(
            style: _headline,
            children: [
              const TextSpan(text: 'See what they'),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: YakkuPalette.Ink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'really think',
                      style: AppTextStyles.brand(
                        fontSize: 46,
                        color: YakkuPalette.Gold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const AppText.body('Anonymous answers.'),
      ],
    );
  }
}

/// Slide 1 art: the question you asked, then the anonymous replies to it.
/// Laid out at a fixed width and scaled to fit.
class _AskPreview extends StatelessWidget {
  const _AskPreview({required this.deal, required this.origin});

  /// Runs 0 to 1 while the replies are dealt into place.
  final Animation<double> deal;

  /// The widget whose bottom edge the replies start from.
  final GlobalKey origin;

  static const _width = 330.0;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: _width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Dealt(
                      deal: deal,
                      origin: origin,
                      interval: const Interval(0, 0.7),
                      spin: _radians(-18),
                      child: const _BreakupCard(),
                    ),
                  ),
                  const SizedBox(width: 0),
                  Expanded(
                    // Sits a little lower than the first card.
                    child: Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: _Dealt(
                        deal: deal,
                        origin: origin,
                        interval: const Interval(0.15, 0.85),
                        spin: _radians(16),
                        child: const _FaceCard(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _Dealt(
              deal: deal,
              origin: origin,
              interval: const Interval(0.3, 1),
              spin: _radians(-12),
              child: const _ReplyStack(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Moves [child] from the bottom centre of [origin] to its own place, growing
/// and untwisting on the way.
class _Dealt extends StatefulWidget {
  const _Dealt({
    required this.deal,
    required this.origin,
    required this.interval,
    required this.spin,
    required this.child,
  });

  final Animation<double> deal;
  final GlobalKey origin;

  /// The part of [deal] in which this card travels.
  final Interval interval;

  /// Extra tilt at the start, in radians.
  final double spin;

  final Widget child;

  @override
  State<_Dealt> createState() => _DealtState();
}

class _DealtState extends State<_Dealt> {
  static const _startScale = 0.5;

  /// From the card's resting centre to the start point, in its own pixels.
  /// Known only after the first layout.
  Offset? _from;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Measured again if the screen changes or the splash lifts.
    MediaQuery.sizeOf(context);
    MediaQuery.paddingOf(context);
    SplashCover.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final card = context.findRenderObject()! as RenderBox;
    final origin =
        widget.origin.currentContext!.findRenderObject()! as RenderBox;
    final edge = origin.localToGlobal(origin.size.bottomCenter(Offset.zero));
    setState(
      () => _from = card.globalToLocal(edge) - card.size.center(Offset.zero),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.deal,
      child: widget.child,
      builder: (context, child) {
        final time = widget.interval.transform(widget.deal.value);
        // Overshoots a little, so the card snaps into place.
        final t = Curves.easeOutBack.transform(time);
        return Opacity(
          // Hidden until the start point is known.
          opacity: _from == null ? 0 : 1,
          child: Transform.translate(
            offset: (_from ?? Offset.zero) * (1 - t),
            child: Transform.rotate(
              angle: widget.spin * (1 - t),
              child: Transform.scale(
                scale: _startScale + (1 - _startScale) * t,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AskedCard extends StatelessWidget {
  const _AskedCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: YakkuPalette.Ink,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: AppBorderStyles.border(),
        boxShadow: AppBorderStyles.shadow(YakkuPalette.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOU ASKED',
            style: AppTextStyles.eyebrow.copyWith(color: YakkuPalette.Gold),
          ),
          const SizedBox(height: 8),
          Text(
            'Would you trust me with a secret?',
            style: AppTextStyles.cardQuestion(
              color: YakkuPalette.white,
              fontSize: 28,
            ),
          ),
        ],
      ),
    );
  }
}

double _radians(double degrees) => degrees * math.pi / 180;

/// Yellow reply, tilted to the left.
class _BreakupCard extends StatelessWidget {
  const _BreakupCard();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: _radians(-5),
      child: const _ReplyCard(
        color: YakkuPalette.butterSoft,
        text: '“You never\ntold anyone\nabout my\nbreakup.”',
        eyes: _Eyes.happy,
        faceScale: 1,
      ),
    );
  }
}

/// Lavender reply, tilted to the right.
class _FaceCard extends StatelessWidget {
  const _FaceCard();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: _radians(4),
      child: const _ReplyCard(
        color: YakkuPalette.accentPurple,
        text: '“Yes. But your\nface gives\neverything\naway.”',
        eyes: _Eyes.wink,
        faceScale: 1,
      ),
    );
  }
}

/// The front reply with two more cards fanned out behind it.
class _ReplyStack extends StatelessWidget {
  const _ReplyStack();

  static const _width = 248.0;

  /// A blank card the size of the front one, tilted and shifted behind it.
  Widget _backCard(Color color, double degrees, Offset offset) {
    return Positioned.fill(
      child: Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: _radians(degrees),
          child: DecoratedBox(decoration: _replyDecoration(color)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _width,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _backCard(YakkuPalette.accentGreen, 4, const Offset(8, 15)),
          _backCard(YakkuPalette.butterSoft, -5, const Offset(3, 14)),
          Transform.rotate(
            angle: _radians(-2),
            child: const _ReplyCard(
              color: YakkuPalette.pinkTint,
              text:
                  '“I already told you my biggest one. You just don’t know '
                  'it was ',
              blurred: 'you',
              eyes: _Eyes.lidded,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin ink border and hard ink shadow shared by the reply cards.
BoxDecoration _replyDecoration(Color color) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(AppRadii.field),
  border: Border.all(color: YakkuPalette.Ink, width: 1),
  boxShadow: const [BoxShadow(color: YakkuPalette.Ink, offset: Offset(0, 4))],
);

class _ReplyCard extends StatelessWidget {
  const _ReplyCard({
    required this.color,
    required this.text,
    required this.eyes,
    this.blurred,
    this.faceScale = 1,
  });

  final Color color;
  final String text;
  final _Eyes eyes;

  /// A word hidden behind a blur, shown after [text] and before the closing
  /// quote.
  final String? blurred;

  /// Size of the face, 1 being 30 px across.
  final double faceScale;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.label.copyWith(fontSize: 14, height: 1);
    final quote = Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text),
          if (blurred != null) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Text(blurred!, style: style),
              ),
            ),
            const TextSpan(text: '”'),
          ],
        ],
      ),
      // The hidden word is decoration, so it is not read out.
      semanticsLabel: blurred == null ? null : '$text hidden”',
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: _replyDecoration(color),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(eyes: eyes, scale: faceScale),
          const SizedBox(width: 8),
          Expanded(child: quote),
        ],
      ),
    );
  }
}

/// Eye styles of the "ü" face.
enum _Eyes { happy, wink, lidded }

/// The "ü" face from the Yakku logo in a white circle.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.eyes, this.scale = 1});

  final _Eyes eyes;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30 * scale,
      height: 30 * scale,
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        shape: BoxShape.circle,
        border: Border.all(color: YakkuPalette.Ink, width: 1),
      ),
      child: CustomPaint(painter: _FacePainter(eyes, scale: scale)),
    );
  }
}

class _FacePainter extends CustomPainter {
  const _FacePainter(this.eyes, {this.scale = 1});

  final _Eyes eyes;

  /// Grows or shrinks the whole face.
  final double scale;

  // All in px of the 30 px design size.
  static const _mouthSize = 25.0;
  static const _mouthBaseline = 23.4;

  /// Marcellus has one weight only, so the u is thickened with an outline.
  static const _mouthBoldness = 0.9;

  static const _eyeY = 7.4;
  static const _eyeGap = 3.9; // From the middle of the face to each eye.
  static const _dotRadius = 1.7;
  static const _arcRadius = 2.3;
  static const _arcWidth = 1.5;
  static const _lidRadius = 2.2;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    // Draw at the design size, then let the canvas scale it.
    canvas.scale(scale);
    final middle = canvasSize.width / scale / 2;

    _paintMouth(canvas, middle);

    final left = Offset(middle - _eyeGap, _eyeY);
    final right = Offset(middle + _eyeGap, _eyeY);
    switch (eyes) {
      case _Eyes.happy:
        _paintArc(canvas, left);
        _paintArc(canvas, right);
      case _Eyes.wink:
        canvas.drawCircle(left, _dotRadius, Paint()..color = YakkuPalette.Ink);
        _paintArc(canvas, right);
      case _Eyes.lidded:
        _paintLid(canvas, left);
        _paintLid(canvas, right);
    }
  }

  void _paintMouth(Canvas canvas, double middle) {
    final fill = Paint()..color = YakkuPalette.Ink;
    final outline = Paint()
      ..color = YakkuPalette.Ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = _mouthBoldness
      ..strokeJoin = StrokeJoin.round;
    for (final brush in [fill, outline]) {
      final mouth = TextPainter(
        text: TextSpan(
          text: 'u',
          style: TextStyle(
            fontFamily: 'Marcellus',
            fontSize: _mouthSize,
            foreground: brush,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      mouth.paint(
        canvas,
        Offset(
          middle - mouth.width / 2,
          _mouthBaseline -
              mouth.computeDistanceToActualBaseline(TextBaseline.alphabetic),
        ),
      );
      mouth.dispose();
    }
  }

  /// A smiling closed eye, like "^" with a round top.
  void _paintArc(Canvas canvas, Offset eye) {
    canvas.drawArc(
      // Lowered so the arc, not its circle, is centred on the eye.
      Rect.fromCircle(
        center: eye.translate(0, _arcRadius * 0.7),
        radius: _arcRadius,
      ),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      Paint()
        ..color = YakkuPalette.Ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = _arcWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  /// A half-closed eye: the lower half of a dot, flat on top.
  void _paintLid(Canvas canvas, Offset eye) {
    canvas.drawArc(
      Rect.fromCircle(
        center: eye.translate(0, -_lidRadius / 2),
        radius: _lidRadius,
      ),
      0,
      math.pi,
      true,
      Paint()..color = YakkuPalette.Ink,
    );
  }

  @override
  bool shouldRepaint(_FacePainter old) =>
      old.eyes != eyes || old.scale != scale;
}
