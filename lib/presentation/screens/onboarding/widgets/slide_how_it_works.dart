import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/compare_step_card.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/onboarding_ramp.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/share_step_card.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/vibe_check_card.dart';
import 'package:yakku/presentation/ui/ui.dart';

class SlideHowItWorks extends StatelessWidget {
  const SlideHowItWorks({
    super.key,
    required this.step,
    required this.labels,
    required this.progress,
    required this.onStepSelected,
  });

  final int step;
  final List<String> labels;
  final Animation<double> progress;
  final ValueChanged<int> onStepSelected;

  static const _titles = [
    'Pick a question.',
    'Pick your guess.',
    'Share it. Friends answer anonymously.',
    'See if they agree.',
  ];

  /// How long each step is on screen: up to the end of its own animation, then
  /// the fade out. Change these with the card animations.
  static const stepDurations = [
    Duration(milliseconds: 2000), // Ask: nothing moves inside the card.
    Duration(milliseconds: 2950), // Guess: tap marker gone at 2.7 s.
    Duration(milliseconds: 3400), // Share: last icon in at 2.16 s.
    Duration(milliseconds: 3400), // Result: sticker in at 2.46 s.
  ];

  /// The cards give their animation times as fractions of this.
  static const _cardTimeline = Duration(seconds: 3);

  static const _fade = Duration(milliseconds: 250);

  int get _stepMs => stepDurations[step].inMilliseconds;

  /// The fade as a fraction of this step.
  double get _fadePart => _fade.inMilliseconds / _stepMs;

  // Fade in at start / out at end of each step cycle.
  double _stepOpacity(double t) =>
      ramp(t, 0, _fadePart) * (1 - ramp(t, 1 - _fadePart, 1));

  // Scale up from center on enter, scale down to center on exit.
  double _stepScale(double t) {
    final enter = Curves.easeOutCubic.transform(ramp(t, 0, _fadePart));
    final exit = Curves.easeInCubic.transform(ramp(t, 1 - _fadePart, 1));
    return (0.88 + 0.12 * enter) * (1 - 0.12 * exit);
  }

  // Vertical proportions of the content + headline sections.
  static const _contentFlex = 10;
  static const _textFlex = 2;
  static const _tabHeight = 42.0;

  Widget _fadeFromCenter({required double t, required Widget child}) {
    return Opacity(
      opacity: _stepOpacity(t),
      child: Transform.scale(
        scale: _stepScale(t),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  Widget _stepBody(double t) {
    return switch (step) {
      0 => VibeCheckCard(key: const ValueKey('ask-step'), t: t),
      1 => VibeCheckCard(
        key: const ValueKey('guess-step'),
        guessed: true,
        t: t,
      ),
      2 => ShareStepCard(key: const ValueKey('share-step'), t: t),
      _ => CompareStepCard(key: const ValueKey('result-step'), t: t),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1: step tabs — fixed height, even gaps.
        SizedBox(
          height: _tabHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < labels.length; i++)
                _StepTab(
                  label: '${i + 1}. ${labels[i]}',
                  selected: i == step,
                  onTap: () => onStepSelected(i),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Section 2: step content — fade + scale from center.
        Expanded(
          flex: _contentFlex,
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              final t = progress.value;
              final cardT = t * _stepMs / _cardTimeline.inMilliseconds;
              return _fadeFromCenter(
                t: t,
                child: SizedBox(
                  width: double.infinity,
                  child: _stepBody(cardT),
                ),
              );
            },
          ),
        ),
        // Section 3: step headline — same center fade.
        Expanded(
          flex: _textFlex,
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              return _fadeFromCenter(
                t: progress.value,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: SizedBox(
                      width: 340,
                      child: _Headline(spans: [TextSpan(text: _titles[step])]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.spans});

  final List<InlineSpan> spans;

  /// Same face as Yakku branding: Bricolage 800, −3.5% tracking.
  static final style = AppTextStyles.brand(fontSize: 36);

  @override
  Widget build(BuildContext context) {
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

class _StepTab extends StatelessWidget {
  const _StepTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.card); // 12
    return Material(
      color: selected ? YakkuPalette.Ink : YakkuPalette.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: YakkuPalette.Line, width: 1),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: selected
                    ? YakkuPalette.white
                    : YakkuPalette.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
