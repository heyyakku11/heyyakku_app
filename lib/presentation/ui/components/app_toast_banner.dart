import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Mint toast surface from the design system.
///
/// Fill: mint · title: dark green · secondary: muted green.
class AppToastBanner extends StatelessWidget {
  const AppToastBanner({
    super.key,
    required this.message,
    this.detail,
    this.onTap,
  });

  final String message;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: YakkuPalette.accentGreen,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: YakkuPalette.Success,
              fontWeight: AppFontWeights.bold,
            ),
          ),
          if (detail != null && detail!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: AppTextStyles.small.copyWith(
                color: YakkuPalette.SuccessMuted,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}
