import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Framed Caveat sticker — white fill, ink border, hard offset, +4° tilt.
///
/// Label / color come from the caller (API). Max width is [maxWidthFraction]
/// of the parent (default 20%); text wraps within that cap.
class AppFramedSticker extends StatelessWidget {
  const AppFramedSticker(
    this.label, {
    super.key,
    this.color = YakkuPalette.Raspberry,
    this.fontSize = 24,
    this.fill = YakkuPalette.white,
    this.borderColor = YakkuPalette.Ink,
    this.borderWidth = 2,
    this.shadowOffset = const Offset(0, 3),
    this.maxWidthFraction = 1,
    this.labelWidth = 100,
  });

  final String label;
  final Color color;
  final double fontSize;

  final Color fill;
  final Color borderColor;
  final double borderWidth;
  final Offset shadowOffset;

  /// Max sticker width as a fraction of the parent width (default 20%).
  final double maxWidthFraction;

  /// Width of the label. The plate grows with this, up to [maxWidthFraction].
  final double labelWidth;

  /// Fixed design tilt: +4°.
  static const double tiltDegrees = 4;
  static const double radius = AppRadii.card; // 20

  static const _pad = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

  @override
  Widget build(BuildContext context) {
    final textStyle = AppTextStyles.sticker.copyWith(
      color: color,
      fontSize: fontSize,
      height: 1.1,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final dx = shadowOffset.dx.abs();
        final dy = shadowOffset.dy.abs();
        final clearance = EdgeInsets.fromLTRB(4, 4, dx + 6, dy + 6);

        final parentW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        // Cap at 20% of parent (minus shadow clearance).
        final contentMaxW = math.max(
          0.0,
          parentW * maxWidthFraction - clearance.horizontal,
        );

        // final labelText = Text(
        //   label,
        //   textAlign: TextAlign.center,
        //   softWrap: true,
        //   style: textStyle,
        // );
        final labelText = SizedBox(
          width: labelWidth,
          child: Text(
            label,
            textAlign: TextAlign.center,
            softWrap: true,
            style: textStyle,
          ),
        );

        final plate = Container(
          padding: _pad,
          decoration: BoxDecoration(
            color: borderColor,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Opacity(opacity: 0, child: labelText),
        );

        final card = Container(
          padding: _pad,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: labelText,
        );

        return Padding(
          padding: clearance,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxW),
            child: Transform.rotate(
              angle: tiltDegrees * math.pi / 180,
              filterQuality: FilterQuality.medium,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Transform.translate(offset: shadowOffset, child: plate),
                  card,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
