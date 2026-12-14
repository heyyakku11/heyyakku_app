import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/screens/onboarding/widgets/onboarding_ramp.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Vibe-check poll card used by slide 2. Step 1 ("Ask") shows it tilted;
/// step 2 ("Guess", [guessed]) shows it straight with the first option picked.
class VibeCheckCard extends StatelessWidget {
  const VibeCheckCard({super.key, this.guessed = false, this.t = 1});

  final bool guessed;

  /// Progress through the 5s step (0..1). On the Guess step a tap lands on the
  /// first option at ~30% and it turns selected at ~38%.
  final double t;

  static const _options = [
    ('Fully chill', 0.012),
    ('Chaotic', -0.008),
    ('Both, honestly', 0.014),
  ];

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCard(),
            if (guessed) ...[
              const SizedBox(height: 14),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: YakkuPalette.Ink,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Only you see your guess',
                    style: TextStyle(
                      color: YakkuPalette.Ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Transform.rotate(
      // Ask step: −4° tilt; Guess step sits straight.
      angle: guessed ? 0 : -4 * math.pi / 180,
      child: Container(
        width: 330,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: AppBorderStyles.decoration(
          fill: YakkuPalette.accentPurple, // #ECE3FF
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VIBE CHECK',
              style: AppTextStyles.eyebrow.copyWith(
                color: YakkuPalette.purpleInk, // #4A3A8C
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Am I chill or chaotic?',
              style: AppTextStyles.cardQuestion(fontSize: 28),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < _options.length; i++) ...[
              _optionPill(_options[i].$1, _options[i].$2, i),
              if (i < _options.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _optionPill(String label, double angle, int index) {
    final selected = guessed && index == 0 && t >= 0.38;
    final tap = guessed && index == 0 ? ramp(t, 0.28, 0.38) : 0.0;
    return Transform.rotate(
      angle: guessed ? 0 : angle,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _optionBox(label, selected),
          if (tap > 0)
            // Gold tap marker that presses onto the option, then fades.
            Positioned(
              left: 58,
              top: 0,
              bottom: 0,
              child: Center(
                child: Opacity(
                  opacity: (tap * (1 - ramp(t, 0.75, 0.9))).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 1.4 - 0.4 * tap,
                    child: Container(
                      width: 42,
                      height: 42,
                      // See-through, so the option shows under the marker.
                      decoration: BoxDecoration(
                        color: YakkuPalette.Gold.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: YakkuPalette.Gold.withValues(alpha: 0.85),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _optionBox(String label, bool selected) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: selected ? YakkuPalette.Ink : YakkuPalette.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontSize: 16,
                color: selected ? YakkuPalette.white : YakkuPalette.bodyInk,
              ),
            ),
          ),
          if (selected)
            const Icon(
              Icons.check_rounded,
              size: 18,
              color: YakkuPalette.white,
            ),
        ],
      ),
    );
  }
}
