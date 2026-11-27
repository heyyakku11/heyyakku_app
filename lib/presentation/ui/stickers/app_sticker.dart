import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Hand-written Caveat sticker. Max one per screen; tilt −4°…+3° (or ±4° for
/// verdict stickers).
class AppSticker extends StatelessWidget {
  const AppSticker(
    this.label, {
    super.key,
    this.color = YakkuPalette.Raspberry,
    this.fontSize = 28,
    this.tiltDegrees = -4,
  });

  final String label;
  final Color color;
  final double fontSize;

  /// Rotation in degrees. Design range: −4 … +3 (verdicts use ±4).
  final double tiltDegrees;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tiltDegrees * math.pi / 180,
      child: Text(
        label,
        style: AppTextStyles.sticker.copyWith(
          color: color,
          fontSize: fontSize,
        ),
      ),
    );
  }
}

/// Verdict sticker chrome: Caveat 700 · 28 · 2px ink border · 12px radius,
/// hangs half off the top edge of its parent (caller positions it).
enum AppVerdictKind {
  /// White fill, raspberry text, +4°.
  plotTwist,

  /// Mint fill, dark green text, −4°.
  bangOn,
}

class AppVerdictSticker extends StatelessWidget {
  const AppVerdictSticker({
    super.key,
    required this.kind,
    this.label,
  });

  const AppVerdictSticker.plotTwist({super.key, this.label = 'Plot twist.'})
      : kind = AppVerdictKind.plotTwist;

  const AppVerdictSticker.bangOn({super.key, this.label = 'Bang on.'})
      : kind = AppVerdictKind.bangOn;

  final AppVerdictKind kind;
  final String? label;

  static const double fontSize = 28;
  static const double borderWidth = 2;
  static const double radius = AppRadii.md; // 12

  @override
  Widget build(BuildContext context) {
    final isPlotTwist = kind == AppVerdictKind.plotTwist;
    final fill = isPlotTwist ? YakkuPalette.white : YakkuPalette.accentGreen;
    final textColor =
        isPlotTwist ? YakkuPalette.Raspberry : YakkuPalette.Success;
    final tilt = isPlotTwist ? 4.0 : -4.0;
    final text = label ?? (isPlotTwist ? 'Plot twist.' : 'Bang on.');

    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: YakkuPalette.Ink, width: borderWidth),
        ),
        child: Text(
          text,
          style: AppTextStyles.sticker.copyWith(
            color: textColor,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}
