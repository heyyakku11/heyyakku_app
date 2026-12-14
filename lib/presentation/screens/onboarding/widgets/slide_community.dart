import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/ui.dart';

class SlideCommunity extends StatelessWidget {
  const SlideCommunity({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            clipBehavior: Clip.none,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Transform.rotate(
                  angle: -0.04,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    decoration: BoxDecoration(
                      color: YakkuPalette.Ink,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      boxShadow: const [
                        BoxShadow(
                          color: YakkuPalette.primary,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _Chip(
                              label: 'community',
                              color: YakkuPalette.Gold,
                              textColor: YakkuPalette.Ink,
                            ),
                            Transform.rotate(
                              angle: 0.07,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: YakkuPalette.white,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.md,
                                  ),
                                  border: Border.all(
                                    color: YakkuPalette.Ink,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  'No judgement.',
                                  style: AppTextStyles.stickerSmall.copyWith(
                                    color: YakkuPalette.primary,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'My best friend tries to flirt with my girlfriend. '
                          'Do I say something?',
                          style: AppTextStyles.cardQuestion(
                            fontSize: 26,
                            color: YakkuPalette.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const _Chip(
                          label: '38 answers',
                          color: YakkuPalette.white,
                          textColor: YakkuPalette.Ink,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _AnswerBubble(
                  angle: 0.01,
                  text: 'Talk to him alone first. Not in front of her.',
                ),
                const SizedBox(height: 6),
                const _AnswerBubble(
                  angle: -0.04,
                  text: 'Ask her how she feels before you say anything to him.',
                ),
                const SizedBox(height: 22),
                Text(
                  "Ask the community what you can\'t ask your friends.",
                  style: AppTextStyles.brand(fontSize: 36),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AnswerBubble extends StatelessWidget {
  const _AnswerBubble({required this.text, required this.angle});

  final String text;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        margin: const EdgeInsets.only(left: 16, right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: YakkuPalette.white,
          borderRadius: BorderRadius.circular(AppRadii.field),
          border: Border.all(color: YakkuPalette.Ink, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: YakkuPalette.accentGreen,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Text(
                'been there',
                style: AppTextStyles.label.copyWith(
                  color: YakkuPalette.forestGreen,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(text, style: AppTextStyles.body.copyWith(height: 1.25)),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(color: textColor, fontSize: 14),
        ),
      ),
    );
  }
}
