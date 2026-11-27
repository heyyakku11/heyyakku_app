import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Small gold plan chip under a question after unlock / payment.
///
/// e.g. "Unlocked · This card", "Yakku Lite · 2 cards left · 7 days".
class AppPlanChip extends StatelessWidget {
  const AppPlanChip(
    this.label, {
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: YakkuPalette.Gold,
        borderRadius: BorderRadius.circular(AppRadii.tag),
      ),
      child: Text(
        label,
        style: AppTextStyles.small.copyWith(
          color: YakkuPalette.Ink,
          fontWeight: AppFontWeights.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}
