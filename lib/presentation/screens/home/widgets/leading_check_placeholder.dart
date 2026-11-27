import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/auth/open_sign_up.dart';
import 'package:yakku/presentation/screens/profile/my_cards_screen.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Shown in place of [LeadingCheckCard] once every live check is used.
class LeadingCheckPlaceholder extends StatelessWidget {
  const LeadingCheckPlaceholder({super.key});

  static const _eyebrow = 'ALL CAUGHT UP';
  static const _title = 'New checks every Monday';
  static const _body =
      'You asked every live check this week. Fresh ones drop Monday — '
      'meanwhile, check in on the cards you already shared.';
  static const _cta = 'View my cards';

  Future<void> _openMyCards(BuildContext context) async {
    if (!AppScope.of(context).authController.isLoggedIn) {
      openSignUp(context);
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const MyCardsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppBorderStyles.decoration(fill: YakkuPalette.pinkMist),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppDropBadge(
              _eyebrow,
              fill: YakkuPalette.Ink,
              textColor: YakkuPalette.white,
              dotColor: YakkuPalette.Gold,
            ),
            const SizedBox(height: 14),
            Text(
              _title,
              style: AppTextStyles.brand(
                fontSize: 30,
                color: YakkuPalette.Ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _body,
              style: AppTextStyles.body.copyWith(
                fontSize: 14.5,
                height: 1.4,
                color: YakkuPalette.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            AppFilledButton.primary(
              label: _cta,
              icon: Icons.collections_bookmark_outlined,
              onPressed: () => _openMyCards(context),
            ),
          ],
        ),
      ),
    );
  }
}
