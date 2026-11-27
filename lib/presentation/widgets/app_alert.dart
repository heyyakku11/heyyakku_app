import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Shared popup typography. Every popup uses the DM Sans family:
/// - Title → DM Sans 22, medium (500)
/// - Message → DM Sans body, regular (400)
/// - Actions → DM Sans 16, medium (500)
abstract final class AppDialogStyles {
  static TextStyle title({Color color = YakkuPalette.Ink}) =>
      AppTextStyles.body.copyWith(
        fontFamily: AppFonts.sans,
        fontSize: 22,
        height: 1.25,
        fontWeight: AppFontWeights.medium,
        color: color,
      );

  static TextStyle message({Color color = YakkuPalette.textSecondary}) =>
      AppTextStyles.body.copyWith(
        fontFamily: AppFonts.sans,
        fontWeight: AppFontWeights.regular,
        color: color,
        height: 1.4,
      );

  static TextStyle action({Color color = YakkuPalette.primary}) =>
      AppTextStyles.body.copyWith(
        fontFamily: AppFonts.sans,
        fontSize: 16,
        fontWeight: AppFontWeights.medium,
        color: color,
      );
}

/// Yakku-styled [AlertDialog] used by every app popup.
class YakkuAlertDialog extends StatelessWidget {
  const YakkuAlertDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.actions = const <Widget>[],
    this.titleLeading,
  });

  final String title;
  final String? message;

  /// Optional custom body; wins over [message] when both are set.
  final Widget? content;

  /// Optional icon (or other widget) shown before the title.
  final Widget? titleLeading;

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(title, style: AppDialogStyles.title());
    return AlertDialog(
      backgroundColor: YakkuPalette.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      title: titleLeading == null
          ? titleText
          : Row(
              children: [
                titleLeading!,
                const SizedBox(width: 10),
                Expanded(child: titleText),
              ],
            ),
      content: content ??
          (message == null
              ? null
              : Text(message!, style: AppDialogStyles.message())),
      actions: actions,
    );
  }
}

/// Brand-styled dialog action button.
class YakkuAlertAction extends StatelessWidget {
  const YakkuAlertAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = YakkuPalette.primary,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(label, style: AppDialogStyles.action(color: color)),
    );
  }
}

/// Returns `true` for the confirm action, `false` for cancel, and `null`
/// when the dialog is dismissed.
Future<bool?> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'OK',
  String cancelLabel = 'Cancel',
  Color confirmColor = YakkuPalette.primary,
  bool barrierDismissible = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return YakkuAlertDialog(
        title: title,
        message: message,
        actions: [
          YakkuAlertAction(
            label: cancelLabel,
            color: YakkuPalette.textSecondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          YakkuAlertAction(
            label: confirmLabel,
            color: confirmColor,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    },
  );
}

Future<void> showAppAlert(
  BuildContext context, {
  String title = 'Notice',
  required String message,
  String buttonLabel = 'OK',
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return YakkuAlertDialog(
        title: title,
        message: message,
        actions: [
          YakkuAlertAction(
            label: buttonLabel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );
}
