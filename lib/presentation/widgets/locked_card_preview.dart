import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Locked-results preview for checks, fun cards, and own-question cards.
///
/// Layout matches the locked-state design: Yakku wordmark + category tag,
/// the question, and three muted skeleton bars instead of answer options.
class LockedCardPreview extends StatelessWidget {
  const LockedCardPreview({
    super.key,
    required this.question,
    this.category,
    this.backgroundColor,
    this.categoryColor,
    this.questionColor,
    this.barCount = 3,
  });

  final String question;

  /// Small caps label top-right, e.g. "TRUST CHECK" or "YOUR QUESTION".
  final String? category;

  final Color? backgroundColor;
  final Color? categoryColor;
  final Color? questionColor;

  /// How many locked skeleton bars to show (design default: 3).
  final int barCount;

  static const _ink = YakkuPalette.Ink;
  static const _fallbackBg = YakkuPalette.mint;
  static const _tilt = -4 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? _fallbackBg;
    final label = (category ?? '').trim();
    final bars = barCount.clamp(1, 5);
    final muted = Color.lerp(bg, _ink, 0.22) ?? const Color(0xFFBCCDC0);
    final tagFg =
        categoryColor ??
        (Color.lerp(bg, _ink, 0.55) ?? YakkuPalette.bodyInk);
    final questionFg = questionColor ?? _ink;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Transform.rotate(
        angle: _tilt,
        filterQuality: FilterQuality.medium,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: _ink, width: 2),
            boxShadow: const [BoxShadow(color: _ink, offset: Offset(0, 5))],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const YakkuWordmark(
                      fontSize: 22,
                      dotColor: YakkuPalette.Dot,
                    ),
                    if (label.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: tagFg,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  question,
                  style: AppTextStyles.brand(
                    fontSize: 26,
                    color: questionFg,
                  ).copyWith(height: 1.12),
                ),
                const SizedBox(height: 22),
                for (var i = 0; i < bars; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _SkeletonBar(color: muted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
