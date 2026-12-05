import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/share/card_share_screen.dart';
import 'package:yakku/presentation/screens/share/share_destinations.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// "Share your result": the poster of an ended card (the check, the question
/// and You vs Your circle, no names, counts or reasons). Friends receive the
/// result card itself. The URL is not copied, Copy link is hidden, and
/// Instagram Story opens straight away with no link-sticker sheet.
class ShareResultScreen extends StatelessWidget {
  const ShareResultScreen({
    super.key,
    required this.shareCode,
    required this.question,
    required this.myLabel,
    required this.crowdLabel,
    required this.crowdPercent,
    this.verdict,
    this.pickLabel,
    this.tag = 'Mirror Check',
    this.options = const [],
    this.minVotes = 3,
  });

  /// The card's share code: the link that gets shared.
  final String shareCode;
  final String question;

  /// The viewer's own answer.
  final String myLabel;

  /// The circle's top answer and the share of voters who picked it.
  final String crowdLabel;
  final int crowdPercent;

  /// "Plot twist." or "Bang on."; null when there is no pick to compare.
  final String? verdict;

  /// The sharer's own pick when it is one of the listed answers; the web result page shows it as "You".
  final String? pickLabel;

  /// The check's type name, shown above the question.
  final String tag;
  final List<String> options;
  final int minVotes;

  @override
  Widget build(BuildContext context) {
    Widget poster({double width = 310}) => ResultPoster(
      tag: tag,
      question: question,
      myLabel: myLabel,
      crowdLabel: crowdLabel,
      crowdPercent: crowdPercent,
      verdict: verdict,
      width: width,
    );

    return CardShareScreen(
      title: 'Share your result',
      minVotes: minVotes,
      attachLink: false,
      showStoryTip: false,
      confirmAfterStory: false,
      destinations: resultShareDestinations,
      buildPayload: () => SharePayload.create(
        shareCode: shareCode,
        question: question,
        options: options,
        // The link opens the result on the website, not the voting form.
        path: 'result',
        query: pickLabel == null ? null : {'you': pickLabel!},
      ),
      preview: poster(),
      // Same 360x640 story canvas as a check card: the poster keeps its own
      // height and sits in the middle, instead of stretching to the frame.
      story: ResultStoryCanvas(child: poster(width: double.infinity)),
    );
  }
}

/// 360x640 Instagram Story frame. The result card keeps its own height and is
/// centered, matching a shared check card rather than filling the story.
class ResultStoryCanvas extends StatelessWidget {
  const ResultStoryCanvas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      height: 640,
      child: ColoredBox(
        color: YakkuPalette.cream,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// The tilted pink result card.
class ResultPoster extends StatelessWidget {
  const ResultPoster({
    super.key,
    required this.tag,
    required this.question,
    required this.myLabel,
    required this.crowdLabel,
    this.crowdPercent,
    this.verdict,
    this.labelFontSize = 20,
    this.width = 310,
  });

  /// Size of the answers inside the two panels; smaller for several lines.
  final double labelFontSize;

  final String tag;
  final String question;

  /// One answer, or several joined by new lines (a personality card's traits).
  final String myLabel;
  final String crowdLabel;

  /// Share of voters behind [crowdLabel]; null hides it.
  final int? crowdPercent;
  final String? verdict;

  /// Card width. The on-screen preview uses 310; the story canvas fills the
  /// padded frame so it matches a shared check card.
  final double width;

  static const _night = Color(0xFF1F191C);

  @override
  Widget build(BuildContext context) {
    final bangOn = verdict == 'Bang on.';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Transform.rotate(
        angle: -4 * math.pi / 180,
        child: Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            color: YakkuPalette.pinkTint,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: _night, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YakkuWordmark(
                fontSize: 22,
                color: _night,
                dotColor: YakkuPalette.Raspberry,
              ),
              const SizedBox(height: 8),
              Text(
                tag.toUpperCase(),
                style: const TextStyle(
                  color: YakkuPalette.Raspberry,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                question,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _night,
                  fontSize: 23,
                  height: 1.12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 38),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: verdict == null ? 0 : 6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _night,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 140,
                          child: Row(
                            children: [
                              Expanded(
                                child: _Panel(
                                  color: YakkuPalette.cardPink,
                                  tag: 'You',
                                  label: myLabel,
                                  labelFontSize: labelFontSize,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _Panel(
                                  color: YakkuPalette.white,
                                  tag: 'Your circle',
                                  percent: crowdPercent == null
                                      ? null
                                      : '$crowdPercent%',
                                  label: crowdLabel,
                                  labelFontSize: labelFontSize,
                                  light: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _night,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: YakkuPalette.white,
                              width: 2,
                            ),
                          ),
                          child: const Text(
                            'vs',
                            style: TextStyle(
                              color: YakkuPalette.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (verdict != null)
                    Positioned(
                      top: -22,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: bangOn
                            ? const AppVerdictSticker.bangOn()
                            : const AppVerdictSticker.plotTwist(),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.color,
    required this.tag,
    required this.label,
    required this.labelFontSize,
    this.percent,
    this.light = false,
  });

  final Color color;
  final String tag;
  final String label;
  final double labelFontSize;
  final String? percent;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    tag,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: light
                          ? YakkuPalette.textSecondary
                          : ResultPoster._night,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (percent != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    percent!,
                    style: const TextStyle(
                      color: YakkuPalette.Raspberry,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ],
            ),
            const Spacer(),
            Text(
              label,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ResultPoster._night,
                fontSize: labelFontSize,
                height: 1.1,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
