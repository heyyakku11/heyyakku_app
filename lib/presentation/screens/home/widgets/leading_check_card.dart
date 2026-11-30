import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/home/ask_friends_check.dart';
import 'package:yakku/data/models/home/mirror_check.dart';
import 'package:yakku/presentation/screens/home/widgets/feed_shared.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Leading (first) card in the live checks list — not tied to a check type.
class LeadingCheckCard extends StatelessWidget {
  const LeadingCheckCard({super.key, required this.check});

  final MirrorCheck check;

  static const _defaultEyebrow = "THIS WEEK'S DROP";
  static const _friendsAddOneLabel = 'They add their own';
  static const _privacyNote = 'Anonymous answers, real opinions';

  @override
  Widget build(BuildContext context) {
    final draft = AskFriendsCheck.fromMirrorCheck(check);
    final eyebrow = (check.eyebrow?.trim().isNotEmpty ?? false)
        ? check.eyebrow!.trim()
        : _defaultEyebrow;
    final displayOptions = _displayOptions(check.options);

    final gradient = check.backgroundGradient;
    final hasGradient = gradient != null && gradient.length >= 2;

    return GestureDetector(
      onTap: () => openAskFriendsCheck(context, draft),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: hasGradient ? null : check.backgroundColor,
          gradient: hasGradient
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gradient,
                )
              : null,
          borderRadius: AppBorderStyles.borderRadius,
          border: AppBorderStyles.border(),
          boxShadow: AppBorderStyles.shadow(),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge on the left, sticker on the right. When the two don't fit
              // side by side (narrow screen / large font), the sticker drops
              // to the next line instead of overflowing.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppDropBadge(eyebrow),
                    if (check.sticker != null)
                      AppFramedSticker(
                        check.sticker!,
                        color: check.stickerColor ?? check.accentColor,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 0),
              Text(
                check.title,
                style: AppTextStyles.brand(
                  fontSize: 34,
                  color: check.foregroundColor,
                ),
              ),
              if (check.question.isNotEmpty &&
                  check.question != check.title) ...[
                const SizedBox(height: 8),
                Text(
                  check.question,
                  style: AppTextStyles.brand(
                    fontSize: 28,
                    color: check.questionColor ?? check.foregroundColor,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              for (var i = 0; i < displayOptions.length; i++) ...[
                _LetteredOption(
                  option: displayOptions[i],
                  check: check,
                  letter:
                      displayOptions[i].letter ?? String.fromCharCode(65 + i),
                ),
                if (i < displayOptions.length - 1) const SizedBox(height: 8),
              ],
              const SizedBox(height: 16),
              _AskNowButton(onTap: () => openAskFriendsCheck(context, draft)),
              const SizedBox(height: 12),
              const _PrivacyNote(label: _privacyNote),
            ],
          ),
        ),
      ),
    );
  }

  List<MirrorCheckOption> _displayOptions(List<MirrorCheckOption> options) {
    final hasOutlined = options.any((option) => option.outlined);
    final cleaned = [
      for (final option in options)
        MirrorCheckOption(
          label: option.label,
          letter: option.letter,
          trailing: option.trailing,
          outlined: option.outlined,
        ),
    ];

    if (hasOutlined) return cleaned;

    return [
      ...cleaned,
      MirrorCheckOption(
        label: _friendsAddOneLabel,
        letter: String.fromCharCode(65 + cleaned.length),
        outlined: true,
      ),
    ];
  }
}

class _AskNowButton extends StatelessWidget {
  const _AskNowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: YakkuPalette.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.button),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: YakkuPalette.Raspberry,
            borderRadius: BorderRadius.circular(AppRadii.button),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.ios_share,
                  size: 20,
                  color: YakkuPalette.white,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ask now',
                  style: AppTextStyles.brand(
                    fontSize: 18,
                    color: YakkuPalette.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          size: 14,
          color: YakkuPalette.Ink,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.label.copyWith(
            fontSize: 13,
            fontWeight: AppFontWeights.medium,
            color: YakkuPalette.Ink,
          ),
        ),
      ],
    );
  }
}

class _LetteredOption extends StatelessWidget {
  const _LetteredOption({
    required this.option,
    required this.check,
    required this.letter,
  });

  final MirrorCheckOption option;
  final MirrorCheck check;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final outlined = option.outlined;
    final optionText = check.optionTextColor ?? check.foregroundColor;
    final dashColor = YakkuPalette.Raspberry.withAlpha(120);

    final row = Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 14, 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: outlined
                  ? YakkuPalette.white
                  : YakkuPalette.chipSand.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: Text(
              letter,
              style: AppTextStyles.label.copyWith(
                fontSize: 13,
                color: outlined ? YakkuPalette.Ink : optionText,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              option.label,
              style: AppTextStyles.bodyStrong.copyWith(
                fontSize: 15,
                color: outlined ? YakkuPalette.Ink : optionText,
                fontWeight: outlined
                    ? AppFontWeights.extrabold
                    : AppFontWeights.bold,
              ),
            ),
          ),
          if (outlined)
            const Icon(Icons.add, size: 22, color: YakkuPalette.Raspberry),
          if (option.trailing != null && option.trailing!.isNotEmpty)
            Text(
              option.trailing!,
              style: AppTextStyles.label.copyWith(
                fontSize: 13,
                color: check.foregroundColor.withValues(alpha: 0.35),
              ),
            ),
        ],
      ),
    );

    if (outlined) {
      return CustomPaint(
        painter: _DashedBorderPainter(color: dashColor, radius: AppRadii.field),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: YakkuPalette.white.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          child: row,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: check.chipColor,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: row,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + 6;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
