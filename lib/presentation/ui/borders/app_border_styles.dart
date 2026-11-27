import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// Shared bordered + hard-shadow chrome.
///
/// Question cards: 2px ink border, 28px radius, 6px offset shadow.
/// Floating unlock cards: 2px ink border, 20px radius, 5px offset shadow.
abstract final class AppBorderStyles {
  static const double width = 2;

  /// Question card radius (28).
  static const double radius = AppRadii.question;

  /// Default hard shadow under question cards.
  static const Offset shadowOffset = Offset(0, 6);

  /// Floating unlock card shadow.
  static const Offset unlockShadowOffset = Offset(0, 5);

  static BorderRadius get borderRadius => BorderRadius.circular(radius);

  static Border border([Color color = YakkuPalette.Ink]) =>
      Border.all(color: color, width: width);

  static List<BoxShadow> shadow([Color color = YakkuPalette.Ink]) => [
        BoxShadow(color: color, offset: shadowOffset),
      ];

  static List<BoxShadow> unlockShadow([Color color = YakkuPalette.Ink]) => [
        BoxShadow(color: color, offset: unlockShadowOffset),
      ];

  /// Question card: fill + 2px border + 28px radius + 6px offset shadow.
  static BoxDecoration decoration({
    Color borderColor = YakkuPalette.Ink,
    Color fill = YakkuPalette.white,
    Color? shadowColor,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: borderRadius,
      border: border(borderColor),
      boxShadow: shadow(shadowColor ?? borderColor),
    );
  }

  /// Floating unlock / plan-sheet card: blush fill, 2px ink, 5px ink shadow.
  static BoxDecoration unlockDecoration({
    Color fill = YakkuPalette.unlockBlush,
    Color borderColor = YakkuPalette.Ink,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(AppRadii.card),
      border: border(borderColor),
      boxShadow: unlockShadow(borderColor),
    );
  }

  /// Generic surface card — radius 20, optional soft border.
  static BoxDecoration surface({
    Color fill = YakkuPalette.white,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(AppRadii.card),
      border: borderColor == null
          ? null
          : Border.all(color: borderColor, width: 1),
    );
  }
}
