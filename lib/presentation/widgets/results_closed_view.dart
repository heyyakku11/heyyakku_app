import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Shown for a card that closed before enough friends answered: its results are
/// never released. The owner can ask again or delete the card.
class ResultsClosedView extends StatelessWidget {
  const ResultsClosedView({
    super.key,
    required this.question,
    required this.answered,
    required this.minVotes,
    this.onAskAgain,
    this.onDelete,
  });

  final String question;

  /// Friends who answered, not counting the owner's own answer.
  final int answered;
  final int minVotes;

  /// Null hides the button (the viewer is not the owner).
  final VoidCallback? onAskAgain;
  final VoidCallback? onDelete;

  String get _headline => switch (answered) {
    <= 0 => 'No friends answered',
    1 => 'Only 1 friend answered',
    _ => 'Only $answered friends answered',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: YakkuPalette.accentPurple,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      size: 32,
                      color: YakkuPalette.purpleInk,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    '“$question”',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: YakkuPalette.purpleInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _headline,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.brand(
                      fontSize: 26,
                    ).copyWith(fontWeight: FontWeight.w800, height: 1.15),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We never show results under $minVotes answers, so nobody '
                    'can work out who picked what.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: YakkuPalette.textSecondary,
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onAskAgain != null)
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: onAskAgain,
                    style: FilledButton.styleFrom(
                      backgroundColor: YakkuPalette.primary,
                      foregroundColor: YakkuPalette.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Ask this again',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (onDelete != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: YakkuPalette.textSecondary,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: const Text(
                    'Delete card',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
