import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/borders/app_border_styles.dart';
import 'package:yakku/presentation/ui/buttons/app_buttons.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/ui/text/yakku_wordmark.dart';

/// The shareable personality card: what a friend sees before answering. The
/// traits are blurred so nothing about the owner's guess leaks.
///
/// Portrait 3:4 card, −4° tilt, Yakku offset border, dark CTA chrome.
class PersonalityShareCard extends StatelessWidget {
  const PersonalityShareCard({
    super.key,
    required this.traits,
    this.width,
    this.tiltDegrees = -4,
  });

  /// Trait names shown (blurred) as chips.
  final List<String> traits;

  /// Card width. Null sizes to the parent while staying portrait (3:4).
  final double? width;

  /// Rotation in degrees. Design default: −4° (other way from framed +4°).
  final double tiltDegrees;

  /// Portrait proportion (width : height).
  static const double aspectRatio = 3 / 4;

  static const _placeholders = [
    'good listener',
    "doesn't judge",
    'keeps secrets',
    'honest',
    'encouraging',
    'gives good advice',
    'practical',
    'calm',
    'funny',
    'patient',
  ];

  @override
  Widget build(BuildContext context) {
    final names = traits.isEmpty ? _placeholders : traits;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        // Side margin 0 — full available width, portrait height via aspect.
        final cardW = width ?? maxW;

        return Align(
          alignment: Alignment.topCenter,
          child: Transform.rotate(
            angle: tiltDegrees * math.pi / 180,
            filterQuality: FilterQuality.medium,
            child: SizedBox(
              width: cardW,
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  decoration: BoxDecoration(
                    color: YakkuPalette.Raspberry,
                    borderRadius: AppBorderStyles.borderRadius,
                    border: AppBorderStyles.border(),
                    boxShadow: AppBorderStyles.shadow(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const YakkuWordmark(
                            fontSize: 22,
                            color: YakkuPalette.white,
                            dotColor: YakkuPalette.white,
                          ),
                          const Spacer(),
                          Text(
                            'WHO YOU ARE',
                            style: AppTextStyles.eyebrow.copyWith(
                              color: YakkuPalette.white.withValues(alpha: 0.85),
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Describe me in 3 words',
                        style: AppTextStyles.brand(
                          fontSize: 28,
                          color: YakkuPalette.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: 3.5,
                            sigmaY: 3.5,
                            tileMode: TileMode.decal,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final name in names) _BlurChip(label: name),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Preview-only: dark button chrome, not tappable.
                      IgnorePointer(
                        child: AppFilledButton.dark(
                          label: 'Answer anonymously',
                          icon: Icons.link,
                          onPressed: () {}
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BlurChip extends StatelessWidget {
  const _BlurChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: YakkuPalette.Ink, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        child: Text(
          label,
          style: AppTextStyles.brand(
            fontSize: 18,
            color: YakkuPalette.Ink,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// The Instagram Story version: the same card centred on a pink 9:16 canvas.
/// Sized 360x640 so StoryImageService can render it.
class PersonalityStoryCard extends StatelessWidget {
  const PersonalityStoryCard({super.key, required this.traits});

  final List<String> traits;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      height: 650,
      child: ColoredBox(
        color: YakkuPalette.pinkTintSoft,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Fixed width for the story canvas; same chrome as the preview.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: PersonalityShareCard(traits: traits),
            ),
            const SizedBox(height: 28),
            const _AddLinkSticker(),
          ],
        ),
      ),
    );
  }
}

/// "ADD LINK" pill with three arrows underneath pointing up at it, so the
/// sharer knows where to drop the Instagram link sticker.
class _AddLinkSticker extends StatelessWidget {
  const _AddLinkSticker();

  static const Color _linkBlue = Color(0xFF2F80C8);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: YakkuPalette.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: YakkuPalette.shadowInk10,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.link_rounded, size: 26, color: _linkBlue),
              SizedBox(width: 6),
              Text(
                'add link',
                style: TextStyle(
                  color: _linkBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _PointerArrow(size: 22, angle: -0.25),
            SizedBox(width: 18),
            _PointerArrow(size: 28, angle: 0),
            SizedBox(width: 18),
            _PointerArrow(size: 22, angle: 0.25),
          ],
        ),
      ],
    );
  }
}


class _PointerArrow extends StatelessWidget {
  const _PointerArrow({required this.size, required this.angle});

  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Icon(
        Icons.arrow_upward_rounded,
        size: size,
        color: YakkuPalette.white,
      ),
    );
  }
}