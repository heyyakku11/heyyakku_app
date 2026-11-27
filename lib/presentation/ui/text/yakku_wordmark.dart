import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// "Yakku." brand mark — Bricolage Grotesque 800, tracking −3.5%.
class YakkuWordmark extends StatelessWidget {
  const YakkuWordmark({
    super.key,
    this.fontSize = 28,
    this.color = YakkuPalette.Ink,
    this.dotColor = YakkuPalette.primary,
  });

  final double fontSize;
  final Color color;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.brand(fontSize: fontSize, color: color);
    return Text.rich(
      TextSpan(
        text: 'Yakku',
        style: style,
        children: [
          TextSpan(
            text: '.',
            style: style.copyWith(color: dotColor),
          ),
        ],
      ),
    );
  }
}
