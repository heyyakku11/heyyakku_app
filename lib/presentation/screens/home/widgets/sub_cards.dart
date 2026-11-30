import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/home/ask_friends_check.dart';
import 'package:yakku/data/models/home/mirror_check.dart';
import 'package:yakku/presentation/screens/home/widgets/check_preview_dialog.dart';
import 'package:yakku/presentation/screens/home/widgets/feed_shared.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Home feed section heading ("More checks", "Just for fun") — [AppSectionTag].
class SectionTag extends StatelessWidget {
  const SectionTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(alignment: Alignment.centerLeft, child: AppSectionTag(label));
  }
}

class MoreChecksSection extends StatelessWidget {
  const MoreChecksSection({super.key, required this.checks});

  final List<MirrorCheck> checks;

  @override
  Widget build(BuildContext context) {
    if (checks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Flexible(child: SectionTag('More checks'))],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth * 0.72;
            // Height:width = 1:1.4 → height = width / 1.4
            final cardHeight = cardWidth / SubMirrorCheckCard.aspectRatio;

            return SizedBox(
              height: cardHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: checks.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: cardWidth,
                    child: SubMirrorCheckCard(check: checks[index]),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class SubMirrorCheckCard extends StatelessWidget {
  const SubMirrorCheckCard({
    super.key,
    required this.check,
    this.showTitle = true,
    this.compact = false,
    this.headingFontSize = 24,
  });

  /// Height:width = 1:1.4 → Flutter aspectRatio = width/height = 1.4.
  static const double aspectRatio = 1.4;

  static const double borderWidth = 2;

  /// The question shows at most this many lines.
  static const int _maxHeadlineLines = 3;

  final MirrorCheck check;

  /// The small uppercase check name above the question. Just-for-fun cards leave it out.
  final bool showTitle;

  /// Smaller type and padding, for the grid of all cards.
  final bool compact;

  /// Font size for the question/headline text.
  final double headingFontSize;

  @override
  Widget build(BuildContext context) {
    final draft = AskFriendsCheck.fromMirrorCheck(check);
    final headline = check.question.isNotEmpty ? check.question : check.title;
    final gradient = check.backgroundGradient;
    final hasGradient = gradient != null && gradient.length >= 2;
    // API theme.labelColor → foregroundColor (not accentColor / primary red).
    final typeLabelColor = check.foregroundColor;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: GestureDetector(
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
            borderRadius: BorderRadius.circular(AppRadii.question),
            border: Border.all(color: YakkuPalette.Ink, width: borderWidth),
          ),
          child: Padding(
            padding: EdgeInsets.all(compact ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showTitle) ...[
                  Text(
                    check.title.toUpperCase(),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.eyebrow.copyWith(
                      color: typeLabelColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final style = AppTextStyles.brand(
                        fontSize: headingFontSize,
                        color: YakkuPalette.Ink,
                      );
                      // Up to 3 lines, fewer when the card is too short for
                      // them at this font size, so the text never runs into
                      // the buttons below.
                      final lineHeight =
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(headingFontSize) *
                          (style.height ?? 1.2);
                      final fitLines = constraints.maxHeight.isFinite
                          ? (constraints.maxHeight / lineHeight).floor()
                          : _maxHeadlineLines;
                      return SizedBox(
                        width: double.infinity,
                        child: Text(
                          headline,
                          maxLines: fitLines.clamp(1, _maxHeadlineLines),
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      );
                    },
                  ),
                ),
                // Always one row. FittedBox scales both buttons down together
                // when "Ask now" + "View" are wider than the card, so they
                // never wrap or overflow.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CardPill(
                        label: 'Ask now',
                        filled: true,
                        compact: compact,
                        onTap: () => openAskFriendsCheck(context, draft),
                      ),
                      SizedBox(width: compact ? 6 : 10),
                      _CardPill(
                        label: compact ? null : 'View',
                        icon: Icons.visibility_outlined,
                        compact: compact,
                        onTap: () => showCheckPreviewDialog(context, draft),
                      ),
                    ],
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

class _CardPill extends StatelessWidget {
  const _CardPill({
    required this.onTap,
    this.label,
    this.icon,
    this.filled = false,
    this.compact = false,
  });

  final String? label;
  final IconData? icon;
  final bool filled;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Colors.white : YakkuPalette.Ink;
    return Material(
      color: filled ? YakkuPalette.Ink : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: YakkuPalette.Ink, width: filled ? 0 : 1),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: label == null
                ? (compact ? 9 : 12)
                : (compact ? 12 : 18),
            vertical: compact ? 8 : 11,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 16 : 18, color: foreground),
                if (label != null) const SizedBox(width: 6),
              ],
              if (label != null)
                Text(
                  label!,
                  style: TextStyle(
                    color: foreground,
                    fontSize: compact ? 12.5 : 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
