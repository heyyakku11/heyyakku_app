import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/checks/check_theme.dart';
import 'package:yakku/data/models/home/ask_friends_check.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// The shareable card for a check or poll: what a friend sees before
/// answering. The option texts are blurred so the owner's pick and the
/// answers stay a surprise until the friend opens the link.
///
/// Uses the card's own theme colors when provided; otherwise falls back to
/// the default share-preview look (pink tint / ink / raspberry).
class CheckShareCard extends StatelessWidget {
  const CheckShareCard({
    super.key,
    required this.title,
    required this.question,
    required this.options,
    this.width,
    this.tilt = -0.05,
    this.backgroundColor,
    this.backgroundGradient,
    this.headingColor,
    this.questionColor,
    this.accentColor,
    this.sticker,
    this.stickerColor,
    this.optionBackgroundColor,
    this.optionTextColor,
  });

  /// Builds from an [AskFriendsCheck], preferring its theme colors.
  factory CheckShareCard.fromAskFriendsCheck(
    AskFriendsCheck check, {
    Key? key,
    double? width,
    double tilt = -0.04,
  }) {
    return CheckShareCard(
      key: key,
      title: check.title,
      question: check.question,
      options: check.answerableLabels,
      width: width,
      tilt: tilt,
      backgroundColor: check.backgroundColor,
      backgroundGradient: check.backgroundGradient,
      headingColor: check.foregroundColor,
      questionColor: check.questionColor,
      accentColor: check.accentColor,
      sticker: check.sticker,
      stickerColor: check.stickerColor,
      optionBackgroundColor: check.chipColor,
      optionTextColor: check.optionTextColor,
    );
  }

  /// Small heading such as "Mirror Check". Hidden when it repeats the question.
  final String title;
  final String question;

  /// The answer labels, shown blurred.
  final List<String> options;

  /// Optional fixed width. Null fills the parent (no fixed preview width).
  final double? width;
  final double tilt;

  final Color? backgroundColor;
  final List<Color>? backgroundGradient;
  final Color? headingColor;
  final Color? questionColor;
  final Color? accentColor;
  final String? sticker;
  final Color? stickerColor;
  final Color? optionBackgroundColor;
  final Color? optionTextColor;

  // Defaults only when the card has no theme color.
  static const Color _defaultBg = YakkuPalette.pinkTint;
  static const Color _defaultInk = YakkuPalette.Ink;
  static const Color _defaultAccent = YakkuPalette.Raspberry;

  @override
  Widget build(BuildContext context) {
    final showTitle =
        title.trim().isNotEmpty &&
        title.trim().toLowerCase() != question.trim().toLowerCase();
    final headline = question.trim().isNotEmpty ? question.trim() : title;

    final bg = backgroundColor ?? _defaultBg;
    final gradient = backgroundGradient;
    final hasGradient = gradient != null && gradient.length >= 2;
    final heading = _defaultInk;
    final questionFg = questionColor ?? heading;
    final accent = accentColor ?? _defaultAccent;
    final stickerLabel = (sticker != null && sticker!.trim().isNotEmpty)
        ? sticker!.trim()
        : kCheckSticker;
    final stickerFg = stickerColor ?? accent;
    final optionBg = optionBackgroundColor ?? YakkuPalette.white;
    final optionFg = optionTextColor ?? _defaultInk;

    // Fill parent width unless [width] is set; stay centered when narrower.
    return Align(
      alignment: Alignment.topCenter,
      child: Transform.rotate(
        angle: tilt,
        filterQuality: FilterQuality.medium,
        child: Container(
          width: width ?? double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            color: hasGradient ? null : bg,
            gradient: hasGradient
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: gradient,
                  )
                : null,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: YakkuPalette.Ink, width: 1.5),
            boxShadow: const [
              BoxShadow(color: YakkuPalette.Ink, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wordmark left, sticker right; if they don't fit side by side
              // (narrow screen / large font) the sticker drops to a new line.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  runSpacing: 4,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: YakkuWordmark(fontSize: 24),
                    ),
                    AppFramedSticker(
                      stickerLabel,
                      color: stickerFg,
                      fontSize: 18,
                      maxWidthFraction: 0.30,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 0),
              if (showTitle) ...[
                Text(
                  title,
                  style: AppTextStyles.brand(fontSize: 28, color: heading),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                headline,
                style:
                    AppTextStyles.brand(
                      fontSize: showTitle ? 20 : 22,
                      color: questionFg,
                    ).copyWith(
                      fontWeight: showTitle ? FontWeight.w800 : FontWeight.w800,
                      height: 1.15,
                    ),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < options.length; i++) ...[
                _BlurredOption(
                  letter: String.fromCharCode(65 + i),
                  text: options[i],
                  backgroundColor: optionBg,
                  textColor: optionFg,
                  accentColor: accent,
                ),
                const SizedBox(height: 8),
              ],
              _FriendsAddOption(
                letter: String.fromCharCode(65 + options.length),
                cardColor: bg,
                accentColor: accent,
              ),
              const SizedBox(height: 14),
              Container(
                // 48 is the minimum; the pill grows if the label wraps.
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: YakkuPalette.Ink,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.8),
                      offset: const Offset(0, 2.5),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.link,
                      size: 13,
                      color: YakkuPalette.white,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Answer anonymously',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: YakkuPalette.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlurredOption extends StatelessWidget {
  const _BlurredOption({
    required this.letter,
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    required this.accentColor,
  });

  final String letter;
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  Color.lerp(accentColor, YakkuPalette.white, 0.75) ??
                  YakkuPalette.pinkWash,
            ),
            child: Text(
              letter,
              style: TextStyle(
                color: accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: 3,
                sigmaY: 3,
                tileMode: TileMode.decal,
              ),
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendsAddOption extends StatelessWidget {
  const _FriendsAddOption({
    required this.letter,
    required this.cardColor,
    required this.accentColor,
  });

  final String letter;
  final Color cardColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final fill = Color.lerp(cardColor, YakkuPalette.Ink, 0.08) ?? cardColor;
    final muted = Color.lerp(cardColor, YakkuPalette.Ink, 0.4) ?? accentColor;

    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: YakkuPalette.white,
            ),
            child: Text(
              letter,
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'They add their own',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(Icons.add_rounded, size: 16, color: accentColor),
        ],
      ),
    );
  }
}

/// The Instagram Story version: the card centred on a pink 9:16 canvas, sized
/// 360x640 so StoryImageService can render it.
class CheckStoryCard extends StatelessWidget {
  const CheckStoryCard({
    super.key,
    required this.title,
    required this.question,
    required this.options,
    this.backgroundColor,
    this.backgroundGradient,
    this.headingColor,
    this.questionColor,
    this.accentColor,
    this.sticker,
    this.stickerColor,
    this.optionBackgroundColor,
    this.optionTextColor,
  });

  factory CheckStoryCard.fromAskFriendsCheck(AskFriendsCheck check) {
    return CheckStoryCard(
      title: check.title,
      question: check.question,
      options: check.answerableLabels,
      backgroundColor: check.backgroundColor,
      backgroundGradient: check.backgroundGradient,
      headingColor: check.foregroundColor,
      questionColor: check.questionColor,
      accentColor: check.accentColor,
      sticker: check.sticker,
      stickerColor: check.stickerColor,
      optionBackgroundColor: check.chipColor,
      optionTextColor: check.optionTextColor,
    );
  }

  final String title;
  final String question;
  final List<String> options;
  final Color? backgroundColor;
  final List<Color>? backgroundGradient;
  final Color? headingColor;
  final Color? questionColor;
  final Color? accentColor;
  final String? sticker;
  final Color? stickerColor;
  final Color? optionBackgroundColor;
  final Color? optionTextColor;

  @override
  Widget build(BuildContext context) {
    final canvas = backgroundColor ?? YakkuPalette.pinkTintSoft;
    return SizedBox(
      width: 360,
      height: 640,
      child: ColoredBox(
        color:
            Color.lerp(canvas, YakkuPalette.white, 0.35) ??
            YakkuPalette.pinkTintSoft,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CheckShareCard(
                title: title,
                question: question,
                options: options,
                backgroundColor: backgroundColor,
                backgroundGradient: backgroundGradient,
                headingColor: headingColor,
                questionColor: questionColor,
                accentColor: accentColor,
                sticker: sticker,
                stickerColor: stickerColor,
                optionBackgroundColor: optionBackgroundColor,
                optionTextColor: optionTextColor,
              ),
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
