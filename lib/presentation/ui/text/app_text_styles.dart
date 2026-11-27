import 'package:flutter/material.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// Yakku type scale from the design system.
///
/// - **Display** — Bricolage Grotesque 800, tracking −3.5%
/// - **Body & UI** — DM Sans 400 / 500 / 700 / 800
/// - **Stickers** — Caveat 700
abstract final class AppTextStyles {
  /// Display tracking: −3.5% of font size.
  static const double displayTrackingPercent = -0.035;

  /// Eyebrow tracking: +6% of font size.
  static const double eyebrowTrackingPercent = 0.06;

  static double displayTracking(double fontSize) =>
      fontSize * displayTrackingPercent;

  // ── Display (Bricolage 800) ───────────────────────────────────────────

  static TextStyle _display({
    required double fontSize,
    required double height,
    Color color = YakkuPalette.Ink,
    TextDecoration decoration = TextDecoration.none,
  }) {
    return TextStyle(
      fontFamily: AppFonts.bricolage,
      fontWeight: AppFontWeights.extrabold,
      fontSize: fontSize,
      height: height,
      letterSpacing: displayTracking(fontSize),
      color: color,
      decoration: decoration,
    );
  }

  /// Display XL — 72 / 0.95.
  static TextStyle displayXl({Color color = YakkuPalette.Ink}) =>
      _display(fontSize: 72, height: 0.95, color: color);

  /// H1 screen titles — 38 / 1.04 (range 34–40).
  static TextStyle h1({
    double fontSize = 38,
    Color color = YakkuPalette.Ink,
  }) =>
      _display(fontSize: fontSize, height: 1.04, color: color);

  /// Card question — 26 / 1.05 (range 24–28).
  static TextStyle cardQuestion({
    double fontSize = 26,
    Color color = YakkuPalette.Ink,
  }) =>
      _display(fontSize: fontSize, height: 1.05, color: color);

  /// H2 section titles — 21 / 1.1 (range 20–22).
  static TextStyle h2({
    double fontSize = 21,
    Color color = YakkuPalette.Ink,
  }) =>
      _display(fontSize: fontSize, height: 1.1, color: color);

  /// Brand wordmark (Bricolage 800, −3.5% tracking, lh 1.1).
  static TextStyle brand({
    double fontSize = 28,
    Color color = YakkuPalette.Ink,
    TextDecoration decoration = TextDecoration.none,
  }) =>
      _display(
        fontSize: fontSize,
        height: 1.1,
        color: color,
        decoration: decoration,
      );

  /// Const defaults (letterSpacing precomputed as size × −3.5%).
  static const TextStyle displayXlDefault = TextStyle(
    fontFamily: AppFonts.bricolage,
    fontWeight: AppFontWeights.extrabold,
    fontSize: 72,
    height: 0.95,
    letterSpacing: -2.52,
    color: YakkuPalette.Ink,
  );

  static const TextStyle h1Default = TextStyle(
    fontFamily: AppFonts.bricolage,
    fontWeight: AppFontWeights.extrabold,
    fontSize: 38,
    height: 1.04,
    letterSpacing: -1.33,
    color: YakkuPalette.Ink,
  );

  static const TextStyle cardQuestionDefault = TextStyle(
    fontFamily: AppFonts.bricolage,
    fontWeight: AppFontWeights.extrabold,
    fontSize: 26,
    height: 1.05,
    letterSpacing: -0.91,
    color: YakkuPalette.Ink,
  );

  static const TextStyle h2Default = TextStyle(
    fontFamily: AppFonts.bricolage,
    fontWeight: AppFontWeights.extrabold,
    fontSize: 21,
    height: 1.1,
    letterSpacing: -0.735,
    color: YakkuPalette.Ink,
  );

  // ── Body & UI (DM Sans) ───────────────────────────────────────────────

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Ink,
    fontSize: 15,
    height: 1.45,
    fontWeight: AppFontWeights.regular,
  );

  static const TextStyle small = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.textSecondary,
    fontSize: 12.5,
    height: 1.4,
    fontWeight: AppFontWeights.regular,
  );

  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.white,
    fontSize: 17,
    fontWeight: AppFontWeights.bold,
  );

  static const TextStyle label = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Ink,
    fontSize: 13,
    fontWeight: AppFontWeights.extrabold,
  );

  /// Eyebrow — 11.5 / 800 / +6% tracking / raspberry (render uppercase).
  static const TextStyle eyebrow = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Raspberry,
    fontSize: 11.5,
    height: 1.2,
    fontWeight: AppFontWeights.extrabold,
    letterSpacing: 0.69,
  );

  static const TextStyle link = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.primary,
    fontSize: 13,
    fontWeight: AppFontWeights.medium,
    decoration: TextDecoration.underline,
  );

  static const TextStyle error = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Error,
    fontSize: 13,
    fontWeight: AppFontWeights.bold,
  );

  static const TextStyle monoDigit = TextStyle(
    fontFamily: AppFonts.mono,
    color: YakkuPalette.Ink,
    fontSize: 22,
    fontWeight: AppFontWeights.extrabold,
  );

  // ── Stickers (Caveat 700) ─────────────────────────────────────────────

  static const TextStyle sticker = TextStyle(
    fontFamily: AppFonts.caveat,
    color: YakkuPalette.Raspberry,
    fontSize: 28,
    height: 1.1,
    fontWeight: AppFontWeights.bold,
  );

  static const TextStyle stickerSmall = TextStyle(
    fontFamily: AppFonts.caveat,
    color: YakkuPalette.Raspberry,
    fontSize: 22,
    height: 1.1,
    fontWeight: AppFontWeights.bold,
  );

  static const TextStyle stickerLarge = TextStyle(
    fontFamily: AppFonts.caveat,
    color: YakkuPalette.Raspberry,
    fontSize: 46,
    height: 1.1,
    fontWeight: AppFontWeights.bold,
  );

  // ── Back-compat aliases ───────────────────────────────────────────────

  static const TextStyle display = h1Default;
  static const TextStyle displaySmall = h1Default;
  static const TextStyle headline = h1Default;
  static const TextStyle title = h2Default;
  static const TextStyle titleMedium = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Ink,
    fontSize: 16,
    height: 1.45,
    fontWeight: AppFontWeights.medium,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Ink,
    fontSize: 14,
    height: 1.45,
    fontWeight: AppFontWeights.regular,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.Ink,
    fontSize: 15,
    height: 1.45,
    fontWeight: AppFontWeights.extrabold,
  );
  static const TextStyle caption = small;
  static const TextStyle captionStrong = TextStyle(
    fontFamily: AppFonts.sans,
    color: YakkuPalette.textSecondary,
    fontSize: 12.5,
    height: 1.4,
    fontWeight: AppFontWeights.bold,
  );
  static const TextStyle buttonLarge = button;

  static TextTheme get lightTextTheme => const TextTheme(
        displayLarge: displayXlDefault,
        displayMedium: h1Default,
        headlineMedium: h1Default,
        titleLarge: h2Default,
        titleMedium: titleMedium,
        bodyLarge: body,
        bodyMedium: bodyMedium,
        bodySmall: small,
        labelLarge: button,
        labelMedium: label,
        labelSmall: eyebrow,
      );

  static TextTheme get darkTextTheme => TextTheme(
        displayLarge: displayXl(color: YakkuPalette.nightText),
        displayMedium: h1(color: YakkuPalette.nightText),
        headlineMedium: h1(fontSize: 34, color: YakkuPalette.nightText),
        titleLarge: h2(color: YakkuPalette.nightText),
        titleMedium: titleMedium.copyWith(color: YakkuPalette.nightText),
        bodyLarge: body.copyWith(color: YakkuPalette.nightText),
        bodyMedium: bodyMedium.copyWith(color: YakkuPalette.nightText),
        bodySmall: small.copyWith(color: YakkuPalette.nightMuted),
        labelLarge: button,
        labelMedium: label.copyWith(color: YakkuPalette.nightText),
        labelSmall: eyebrow.copyWith(color: YakkuPalette.nightMuted),
      );
}
