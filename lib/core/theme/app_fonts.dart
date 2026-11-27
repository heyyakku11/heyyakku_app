import 'package:flutter/material.dart';

/// Bundled typefaces. Register matching families in `pubspec.yaml`.
abstract final class AppFonts {
  /// Primary UI typeface (DM Sans variable, roman + italic).
  static const String sans = 'DMSans';

  /// Monospace typeface (DM Mono).
  static const String mono = 'DMMono';

  /// Handwritten display typeface (Caveat variable).
  static const String caveat = 'Caveat';

  /// Display typeface (Bricolage Grotesque variable).
  static const String bricolage = 'BricolageGrotesque';
}

/// Shared text weights used across the app (400 / 500 / 700 / 800).
abstract final class AppFontWeights {
  /// Regular — 400.
  static const FontWeight regular = FontWeight.w400;

  /// Medium — 500.
  static const FontWeight medium = FontWeight.w500;

  /// Bold — 700.
  static const FontWeight bold = FontWeight.w700;

  /// Extra bold — 800.
  static const FontWeight extrabold = FontWeight.w800;
}
