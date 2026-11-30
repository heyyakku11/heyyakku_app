import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Button chrome from the design system.
///
/// - Height: 56
/// - Corner radius: 28
/// - Label: DM Sans / 700 / 17
abstract final class AppButtonMetrics {
  static const double height = 56;
  static const double radius = AppRadii.button;
}

/// Filled button roles (background → label).
enum AppButtonTone {
  /// Pink — every main action.
  primary,

  /// Dark — second action next to a pink button.
  dark,

  /// Red — delete / destructive.
  destructive,

  /// Green — "Download the app" on voter web only.
  download,

  /// Gold — on raspberry or dark cards.
  gold,

  /// White — on raspberry or dark cards.
  white,
}

extension on AppButtonTone {
  Color get background {
    switch (this) {
      case AppButtonTone.primary:
        return YakkuPalette.primary;
      case AppButtonTone.dark:
        return YakkuPalette.Ink;
      case AppButtonTone.destructive:
        return YakkuPalette.Error;
      case AppButtonTone.download:
        return YakkuPalette.successGreen;
      case AppButtonTone.gold:
        return YakkuPalette.Gold;
      case AppButtonTone.white:
        return YakkuPalette.white;
    }
  }

  Color get foreground {
    switch (this) {
      case AppButtonTone.gold:
      case AppButtonTone.white:
        return YakkuPalette.Ink;
      case AppButtonTone.primary:
      case AppButtonTone.dark:
      case AppButtonTone.destructive:
      case AppButtonTone.download:
        return YakkuPalette.white;
    }
  }
}

/// Shared filled CTA. Prefer named constructors / aliases below.
class AppFilledButton extends StatelessWidget {
  const AppFilledButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  });

  /// Pink main action.
  const AppFilledButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  }) : tone = AppButtonTone.primary;

  /// Dark second action beside a pink button.
  const AppFilledButton.dark({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  }) : tone = AppButtonTone.dark;

  /// Red delete action.
  const AppFilledButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  }) : tone = AppButtonTone.destructive;

  /// Green "Download the app" (voter web).
  const AppFilledButton.download({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  }) : tone = AppButtonTone.download;

  /// Gold button on raspberry / dark cards.
  const AppFilledButton.gold({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  }) : tone = AppButtonTone.gold;

  /// White button on raspberry / dark cards.
  const AppFilledButton.white({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.isLoading = false,
    this.fontSize,
  }) : tone = AppButtonTone.white;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonTone tone;
  final IconData? icon;
  final bool expanded;
  final bool isLoading;

  /// Overrides the label font size; defaults to [AppTextStyles.button].
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final bg = tone.background;
    final fg = tone.foreground;
    final labelStyle = AppTextStyles.button.copyWith(
      color: fg,
      fontSize: fontSize,
    );

    final Widget child;
    if (isLoading) {
      child = SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
      );
    } else if (icon == null) {
      child = Text(label, style: labelStyle, textAlign: TextAlign.center);
    } else {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 8),
          // Flexible: the label wraps to the next line when there isn't
          // enough width (narrow screen / large font) instead of overflowing.
          Flexible(
            child: Text(label, style: labelStyle, textAlign: TextAlign.center),
          ),
        ],
      );
    }

    // The height is a minimum, not fixed, so the button grows with a wrapped
    // label.
    return SizedBox(
      width: expanded ? double.infinity : null,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.5),
          disabledForegroundColor: fg,
          elevation: 0,
          minimumSize: const Size(0, AppButtonMetrics.height),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppButtonMetrics.radius),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Pink main CTA.
typedef AppPrimaryButton = AppFilledButton;

/// Alias kept for older call sites (`AppButton(...)` → primary).
class AppButton extends AppFilledButton {
  const AppButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
    super.expanded = true,
    super.isLoading = false,
    super.fontSize,
  }) : super.primary();
}

/// Dark second action next to a pink button.
class AppSecondaryButton extends AppFilledButton {
  const AppSecondaryButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
    super.expanded = true,
    super.isLoading = false,
    super.fontSize,
  }) : super.dark();
}

/// Red delete action.
class AppDestructiveButton extends AppFilledButton {
  const AppDestructiveButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
    super.expanded = true,
    super.isLoading = false,
    super.fontSize,
  }) : super.destructive();
}

/// Green "Download the app" (voter web only).
class AppDownloadButton extends AppFilledButton {
  const AppDownloadButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
    super.expanded = true,
    super.isLoading = false,
    super.fontSize,
  }) : super.download();
}

/// Gold button for raspberry / dark cards.
class AppGoldButton extends AppFilledButton {
  const AppGoldButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
    super.expanded = true,
    super.isLoading = false,
    super.fontSize,
  }) : super.gold();
}

/// White button for raspberry / dark cards.
class AppWhiteButton extends AppFilledButton {
  const AppWhiteButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
    super.expanded = true,
    super.isLoading = false,
    super.fontSize,
  }) : super.white();
}

/// Text / link-style control (e.g. "Not now", "Edit", "Resend code").
class AppTextLinkButton extends StatelessWidget {
  const AppTextLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.underline = false,
    this.strong = false,
    this.fontSize,
    this.fontWeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool underline;
  final bool strong;
  final double? fontSize;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    final base = strong
        ? AppTextStyles.label.copyWith(
            color: color ?? YakkuPalette.primary,
            fontSize: fontSize,
            fontWeight: fontWeight ?? AppFontWeights.extrabold,
            decoration: underline ? TextDecoration.underline : null,
          )
        : AppTextStyles.link.copyWith(
            color: color ?? YakkuPalette.primary,
            fontSize: fontSize,
            fontWeight: fontWeight,
            decoration: underline
                ? TextDecoration.underline
                : TextDecoration.none,
          );

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ?? YakkuPalette.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: base),
    );
  }
}

/// Legacy name for [AppDestructiveButton].
typedef AppOutlinedButton = AppDestructiveButton;
