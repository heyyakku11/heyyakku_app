import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Dark pill badge with a leading dot — e.g. "THIS WEEK'S DROP".
///
/// Label comes from the caller (API); chrome is fixed: ink fill, white
/// uppercase DM Sans, configurable dot color.
class AppDropBadge extends StatelessWidget {
  const AppDropBadge(
    this.label, {
    super.key,
    this.dotColor = YakkuPalette.white,
    this.fill = YakkuPalette.Ink,
    this.textColor = YakkuPalette.white,
  });

  final String label;
  final Color dotColor;
  final Color fill;
  final Color textColor;

  static const double _dotSize = 7;
  static const double _radius = 999;

  @override
  Widget build(BuildContext context) {
    // Hugs its content but never grows past the width it is given (unlike an
    // UnconstrainedBox, which let a long label overflow). A parent Wrap moves
    // the badge to its own line when it doesn't fit next to a sibling.
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.eyebrow.copyWith(
                  color: textColor,
                  fontSize: 11,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
