import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/borders/app_border_styles.dart';

/// Circular floating action with Yakku offset-border chrome.
///
/// 2px ink border + hard ink drop shadow. Press sinks the face onto the
/// shadow (same family as [AppBorderStyles] / section tags).
class AppFloatingButton extends StatefulWidget {
  const AppFloatingButton({
    super.key,
    required this.onPressed,
    this.icon = Icons.add_rounded,
    this.fill = YakkuPalette.Raspberry,
    this.iconColor = YakkuPalette.white,
    this.semanticLabel = 'Create',
    this.diameter = 60,
    this.iconSize = 36,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final Color fill;
  final Color iconColor;
  final String semanticLabel;
  final double diameter;
  final double iconSize;

  /// Matches [AppSectionTag] / unlock hard-shadow offset.
  static const double shadowOffset = 4;

  static const double borderWidth = AppBorderStyles.width;

  @override
  State<AppFloatingButton> createState() => _AppFloatingButtonState();
}

class _AppFloatingButtonState extends State<AppFloatingButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final shadow = AppFloatingButton.shadowOffset;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        // Reserve shadow height so the button doesn't jump on press.
        child: SizedBox(
          width: widget.diameter,
          height: widget.diameter + shadow,
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              curve: Curves.easeOut,
              width: widget.diameter,
              height: widget.diameter,
              alignment: Alignment.center,
              transform: Matrix4.translationValues(
                0,
                _pressed ? shadow : 0,
                0,
              ),
              decoration: BoxDecoration(
                color: widget.fill,
                shape: BoxShape.circle,
                border: Border.all(
                  color: YakkuPalette.Ink,
                  width: AppFloatingButton.borderWidth,
                ),
                boxShadow: [
                  BoxShadow(
                    color: YakkuPalette.Ink,
                    offset: Offset(0, _pressed ? 0 : shadow),
                  ),
                ],
              ),
              child: Icon(
                widget.icon,
                color: widget.iconColor,
                size: widget.iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
