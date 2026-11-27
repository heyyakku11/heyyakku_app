import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_limits.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/share/card_share_screen.dart';
import 'package:yakku/presentation/screens/share_result_screen.dart';

/// "Share your result" for a completed personality card: the poster with the
/// owner's three traits against what the circle picked most, then the usual
/// share destinations.
class PersonalityResultShareScreen extends StatelessWidget {
  const PersonalityResultShareScreen({
    super.key,
    required this.shareCode,
    required this.mine,
    required this.circle,
    this.verdict,
  });

  final String shareCode;

  /// The owner's own three guesses.
  final List<String> mine;

  /// What friends picked most, most-picked first.
  final List<String> circle;

  /// "Plot twist." or "Bang on."; null when there is no guess to compare.
  final String? verdict;

  @override
  Widget build(BuildContext context) {
    Widget poster() => ResultPoster(
      tag: 'Who you are',
      question: 'Describe me in 3 words',
      myLabel: mine.isEmpty ? '-' : mine.join('\n'),
      crowdLabel: circle.isEmpty ? '-' : circle.join('\n'),
      verdict: verdict,
      labelFontSize: 16,
    );

    return CardShareScreen(
      title: 'Share your result',
      minVotes: AppLimits.minVotesToReveal,
      buildPayload: () => SharePayload.personality(shareCode: shareCode),
      preview: poster(),
      // The same poster on a 360x640 canvas for Instagram Stories.
      story: SizedBox(
        width: 360,
        height: 640,
        child: ColoredBox(
          color: YakkuPalette.cream,
          child: Center(child: Transform.scale(scale: 1.1, child: poster())),
        ),
      ),
    );
  }
}
