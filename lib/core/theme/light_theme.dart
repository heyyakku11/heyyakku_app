import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/buttons/app_buttons.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

ThemeData buildLightTheme() {
  final colorScheme = ColorScheme.light(
    primary: YakkuPalette.primary,
    onPrimary: YakkuPalette.white,
    secondary: YakkuPalette.coral,
    surface: YakkuPalette.cream,
    onSurface: YakkuPalette.slate,
    onSurfaceVariant: YakkuPalette.muted,
    outline: YakkuPalette.mist,
    error: YakkuPalette.error,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppFonts.sans,
    colorScheme: colorScheme,
    // Default screen background: cream #FFF9F6.
    scaffoldBackgroundColor: YakkuPalette.cream,
    canvasColor: YakkuPalette.cream,
    // Every AppBar back button (and any BackButton) uses this one icon.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) =>
          const Icon(Icons.arrow_back_ios_new_rounded),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: YakkuPalette.cream,
      foregroundColor: YakkuPalette.slate,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.h2(fontSize: 22),
    ),
    cardTheme: CardThemeData(
      color: YakkuPalette.white,
      elevation: 0,
      margin: EdgeInsets.zero,
    ),
    dividerColor: YakkuPalette.border,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: YakkuPalette.white,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: YakkuPalette.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: YakkuPalette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: YakkuPalette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: YakkuPalette.primary, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: YakkuPalette.primary,
        foregroundColor: YakkuPalette.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(AppButtonMetrics.height),
        textStyle: AppTextStyles.button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppButtonMetrics.radius),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: YakkuPalette.primary,
        foregroundColor: YakkuPalette.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(AppButtonMetrics.height),
        textStyle: AppTextStyles.button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppButtonMetrics.radius),
        ),
      ),
    ),
    textTheme: AppTextStyles.lightTextTheme,
    // Popup dialogs: DM Sans regular title and body (actions set per dialog).
    dialogTheme: DialogThemeData(
      backgroundColor: YakkuPalette.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      titleTextStyle: AppTextStyles.body.copyWith(
        fontSize: 22,
        height: 1.25,
        fontWeight: AppFontWeights.regular,
      ),
      contentTextStyle: AppTextStyles.body.copyWith(
        color: YakkuPalette.textSecondary,
        height: 1.4,
        fontWeight: AppFontWeights.regular,
      ),
    ),
  );
}
