import 'package:flutter/material.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/borders/app_border_styles.dart';
import 'package:yakku/presentation/ui/buttons/app_buttons.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Floating unlock card pinned under locked results / behind plan sheets.
///
/// Blush fill · 2px ink border · 5px ink shadow · 48px raspberry lock ·
/// ink-800 title · pink "Unlock now" button.
class AppUnlockCard extends StatelessWidget {
  const AppUnlockCard({
    super.key,
    required this.title,
    this.subtitle,
    this.buttonLabel = 'Unlock now',
    required this.onUnlock,
    this.isLoading = false,
  });

  final String title;
  final String? subtitle;
  final String buttonLabel;
  final VoidCallback? onUnlock;
  final bool isLoading;

  static const double lockSize = 48;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: AppBorderStyles.unlockDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: lockSize,
            height: lockSize,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: YakkuPalette.Raspberry,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: YakkuPalette.white,
              size: 22,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: YakkuPalette.Ink,
              fontWeight: AppFontWeights.extrabold,
              fontSize: 16,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.small.copyWith(color: YakkuPalette.Muted),
            ),
          ],
          const SizedBox(height: 14),
          AppPrimaryButton(
            label: buttonLabel,
            onPressed: onUnlock,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }
}
