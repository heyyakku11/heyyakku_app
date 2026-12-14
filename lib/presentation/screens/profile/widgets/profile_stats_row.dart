import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// Plain stats under the profile name, no cards: the asks made (polls plus
/// checks) and the votes cast on other people's cards.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    required this.cardsAsked,
    required this.votesCast,
  });

  final int cardsAsked;
  final int votesCast;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Stat(value: cardsAsked, label: 'Asks'),
        const SizedBox(width: 80),
        _Stat(value: votesCast, label: 'Answers'),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: YakkuPalette.Ink,
            fontSize: 22,
            height: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: YakkuPalette.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
