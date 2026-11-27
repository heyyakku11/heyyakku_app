import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// The top bar of a card's results screens: back button on the left, the
/// title centered, and an optional "more" menu on the right. Shared by every
/// card type (poll, check, personality) so their screens look the same.
class CardTopBar extends StatelessWidget {
  const CardTopBar({
    super.key,
    required this.onBack,
    this.onMenu,
    this.title = 'Results',
  });

  final VoidCallback onBack;
  final String title;
  final VoidCallback? onMenu;

  static const _ink = YakkuPalette.textPrimary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _ink,
                size: 18,
              ),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (onMenu != null)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: onMenu,
                tooltip: 'More',
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: _ink,
                  size: 22,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
