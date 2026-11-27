import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Chip / tag tones from the design system.
enum AppChipTone {
  /// Selected — dark fill, white bold label.
  selected,

  /// Unselected — white fill, light border, dark label.
  unselected,

  /// Quiet unselected (regular weight).
  quiet,

  /// Gold status tag (e.g. COMING SOON) — uppercase.
  comingSoon,

  /// Mint success tag (e.g. Queued).
  queued,

  /// Dark meta chip (e.g. Your guess).
  meta,
}

/// Pill chip / tag.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    this.tone = AppChipTone.unselected,
    this.leading,
    this.onTap,
  });

  const AppChip.selected(this.label, {super.key, this.leading, this.onTap})
      : tone = AppChipTone.selected;

  const AppChip.unselected(this.label, {super.key, this.leading, this.onTap})
      : tone = AppChipTone.unselected;

  const AppChip.comingSoon(
    this.label, {
    super.key,
    this.leading,
    this.onTap,
  }) : tone = AppChipTone.comingSoon;

  const AppChip.queued(this.label, {super.key, this.leading, this.onTap})
      : tone = AppChipTone.queued;

  const AppChip.meta(this.label, {super.key, this.leading, this.onTap})
      : tone = AppChipTone.meta;

  final String label;
  final AppChipTone tone;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final spec = _specFor(tone);
    final text = spec.upperCase ? label.toUpperCase() : label;

    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: spec.fill,
        borderRadius: BorderRadius.circular(AppRadii.tag),
        border: spec.borderColor == null
            ? null
            : Border.all(color: spec.borderColor!, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: AppTextStyles.body.copyWith(
              color: spec.foreground,
              fontSize: spec.fontSize,
              fontWeight: spec.weight,
              height: 1.2,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }

  static _ChipSpec _specFor(AppChipTone tone) {
    switch (tone) {
      case AppChipTone.selected:
        return const _ChipSpec(
          fill: YakkuPalette.Ink,
          foreground: YakkuPalette.white,
          weight: AppFontWeights.bold,
        );
      case AppChipTone.unselected:
        return const _ChipSpec(
          fill: YakkuPalette.white,
          foreground: YakkuPalette.Ink,
          borderColor: YakkuPalette.roseBorder,
          weight: AppFontWeights.bold,
        );
      case AppChipTone.quiet:
        return const _ChipSpec(
          fill: YakkuPalette.white,
          foreground: YakkuPalette.Ink,
          borderColor: YakkuPalette.roseBorder,
          weight: AppFontWeights.regular,
        );
      case AppChipTone.comingSoon:
        return const _ChipSpec(
          fill: YakkuPalette.Gold,
          foreground: YakkuPalette.Ink,
          weight: AppFontWeights.bold,
          fontSize: 11,
          upperCase: true,
        );
      case AppChipTone.queued:
        return const _ChipSpec(
          fill: YakkuPalette.accentGreen,
          foreground: YakkuPalette.Success,
          weight: AppFontWeights.bold,
          fontSize: 13,
        );
      case AppChipTone.meta:
        return const _ChipSpec(
          fill: YakkuPalette.Ink,
          foreground: YakkuPalette.white,
          weight: AppFontWeights.regular,
          fontSize: 13,
        );
    }
  }
}

class _ChipSpec {
  const _ChipSpec({
    required this.fill,
    required this.foreground,
    this.borderColor,
    required this.weight,
    this.fontSize = 14,
    this.upperCase = false,
  });

  final Color fill;
  final Color foreground;
  final Color? borderColor;
  final FontWeight weight;
  final double fontSize;
  final bool upperCase;
}
