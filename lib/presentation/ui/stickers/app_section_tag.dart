import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/borders/app_border_styles.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Section title tag — raspberry fill, white Caveat, ink border + hard offset.
///
/// Same chrome family as [AppVerdictSticker] (plot twist / bang on), with the
/// Yakku offset shadow. Used for "More checks", "Just for fun", etc.
class AppSectionTag extends StatelessWidget {
  const AppSectionTag(
    this.label, {
    super.key,
    this.fill = YakkuPalette.Raspberry,
    this.textColor = YakkuPalette.white,
    this.fontSize = 28,
    this.tiltDegrees = -4,
  });

  final String label;
  final Color fill;
  final Color textColor;
  final double fontSize;
  final double tiltDegrees;

  static const double borderWidth = AppBorderStyles.width; // 2
  static const double radius = AppRadii.md; // 12
  static const Offset shadowOffset = Offset(0, 4);

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tiltDegrees * math.pi / 180,
      filterQuality: FilterQuality.medium,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: YakkuPalette.Ink, width: borderWidth),
          boxShadow: const [
            BoxShadow(color: YakkuPalette.Ink, offset: shadowOffset),
          ],
        ),
        child: Text(
          label,
          style: AppTextStyles.sticker.copyWith(
            color: textColor,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}
