import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Shared field chrome (phone row, inputs).
///
/// - Height: 56
/// - Radius: 16 (fields)
/// - Border width: 1.2
abstract final class AppFieldStyles {
  static const double height = 56;
  static const double compactRadius = AppRadii.field;
  static const double fieldRadius = AppRadii.field;
  static const double borderWidth = 1.2;

  static BorderRadius get compactBorderRadius =>
      BorderRadius.circular(compactRadius);

  static BorderRadius get borderRadius => BorderRadius.circular(fieldRadius);

  static OutlineInputBorder outline({
    Color color = YakkuPalette.roseBorder,
    double cornerRadius = fieldRadius,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
      borderSide: BorderSide(color: color, width: borderWidth),
    );
  }

  static OutlineInputBorder focusedOutline({
    Color color = YakkuPalette.primary,
    double cornerRadius = fieldRadius,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
      borderSide: BorderSide(color: color, width: borderWidth),
    );
  }

  /// Compact box (e.g. +91).
  static BoxDecoration compactBox({
    Color borderColor = YakkuPalette.roseBorder,
    Color fill = YakkuPalette.white,
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: compactBorderRadius,
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }

  static TextStyle get valueStyle => AppTextStyles.body.copyWith(
        fontSize: 17,
        fontWeight: AppFontWeights.medium,
        color: YakkuPalette.Ink,
      );

  static TextStyle get hintStyle =>
      AppTextStyles.body.copyWith(color: YakkuPalette.hint);

  static TextStyle get labelStyle => AppTextStyles.label;
}
