import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/buttons/app_buttons.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

ThemeData buildDarkTheme() {
  final colorScheme = ColorScheme.dark(
    primary: YakkuPalette.tealSoft,
    onPrimary: YakkuPalette.night,
    secondary: YakkuPalette.coral,
    surface: YakkuPalette.nightCard,
    onSurface: YakkuPalette.nightText,
    onSurfaceVariant: YakkuPalette.nightMuted,
    outline: YakkuPalette.nightMist,
    error: YakkuPalette.errorDark,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: AppFonts.sans,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: YakkuPalette.night,
    // Every AppBar back button (and any BackButton) uses this one icon.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) =>
          const Icon(Icons.arrow_back_ios_new_rounded),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: YakkuPalette.night,
      foregroundColor: YakkuPalette.nightText,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.h2(
        fontSize: 22,
        color: YakkuPalette.nightText,
      ),
    ),
    cardTheme: CardThemeData(
      color: YakkuPalette.nightCard,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: const BorderSide(color: YakkuPalette.nightMist),
      ),
    ),
    dividerColor: YakkuPalette.nightMist,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: YakkuPalette.nightElevated,
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: YakkuPalette.nightMuted,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: YakkuPalette.nightMist),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: YakkuPalette.nightMist),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: YakkuPalette.tealSoft, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: YakkuPalette.tealSoft,
        foregroundColor: YakkuPalette.night,
        elevation: 0,
        minimumSize: const Size.fromHeight(AppButtonMetrics.height),
        textStyle: AppTextStyles.button.copyWith(color: YakkuPalette.night),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppButtonMetrics.radius),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: YakkuPalette.tealSoft,
        foregroundColor: YakkuPalette.night,
        elevation: 0,
        minimumSize: const Size.fromHeight(AppButtonMetrics.height),
        textStyle: AppTextStyles.button.copyWith(color: YakkuPalette.night),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppButtonMetrics.radius),
        ),
      ),
    ),
    textTheme: AppTextStyles.darkTextTheme,
    dialogTheme: DialogThemeData(
      backgroundColor: YakkuPalette.nightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      titleTextStyle: AppTextStyles.brand(
        fontSize: 22,
        color: YakkuPalette.nightText,
      ),
      contentTextStyle: AppTextStyles.body.copyWith(
        color: YakkuPalette.nightMuted,
        height: 1.4,
      ),
    ),
  );
}
