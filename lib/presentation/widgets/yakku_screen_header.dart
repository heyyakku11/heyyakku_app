import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/theme/yakku_palette.dart';

/// The shared top of a full screen: a back button, a large left-aligned title
/// and an optional one-line subtitle. Place it first in a `SafeArea` `Column`
/// (with `crossAxisAlignment: CrossAxisAlignment.start`).
class YakkuScreenHeader extends StatelessWidget {
  const YakkuScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backEnabled = true,
  });

  final String title;
  final String? subtitle;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  /// False greys the back button out (e.g. while an action is running).
  final bool backEnabled;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: backEnabled
              ? (onBack ?? () => Navigator.of(context).maybePop())
              : null,
          tooltip: 'Back',
          icon: const FaIcon(
            FontAwesomeIcons.chevronLeft,
            size: 16,
            color: YakkuPalette.Ink,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            subtitle == null ? 14 : 6,
          ),
          child: Text(
            title,
            style: const TextStyle(
              color: YakkuPalette.Ink,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Text(
              subtitle,
              style: const TextStyle(
                color: YakkuPalette.textSecondary,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
      ],
    );
  }
}
