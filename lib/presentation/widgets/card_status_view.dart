import 'package:flutter/material.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/ui/ui.dart';

/// Why a shared card can't be answered.
enum CardStatus {
  answered(
    icon: Icons.check_rounded,
    fill: YakkuPalette.accentGreen,
    ink: YakkuPalette.Success,
    title: 'You’ve already answered this one',
    subtitle:
        'One answer per person keeps it fair. '
        'They’ll never know it was you.',
  ),
  closed(
    icon: Icons.schedule_rounded,
    fill: YakkuPalette.butterSoft,
    ink: YakkuPalette.goldInk,
    title: 'This card has closed',
    subtitle: 'Cards stay open for 24 hours. The answers are in.',
  ),
  unavailable(
    icon: Icons.warning_amber_rounded,
    fill: YakkuPalette.accentPurple,
    ink: YakkuPalette.purpleInk,
    title: 'This card isn’t available',
    subtitle: 'It may have been deleted, or the link is wrong.',
  );

  const CardStatus({
    required this.icon,
    required this.fill,
    required this.ink,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;

  /// Pastel tile behind [icon].
  final Color fill;
  final Color ink;
  final String title;
  final String subtitle;
}

/// Full-screen edge case for a shared card: the wordmark on top and a centred
/// icon, title and line of explanation.
class CardStatusView extends StatelessWidget {
  const CardStatusView({
    super.key,
    required this.status,
    required this.onClose,
  });

  final CardStatus status;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: YakkuPalette.cream,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
                  child: Row(
                    children: [
                      const YakkuWordmark(fontSize: 22),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: onClose,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: YakkuPalette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  // Scrolls only when large text doesn't fit the screen.
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(32, 16, 32, 56),
                      child: _StatusMessage(status: status),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.status});

  final CardStatus status;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: status.fill,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(status.icon, size: 28, color: status.ink),
        ),
        const SizedBox(height: 18),
        Text(
          status.title,
          textAlign: TextAlign.center,
          style: AppTextStyles.h2(fontSize: 24),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            status.subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: YakkuPalette.mutedRose,
            ),
          ),
        ),
      ],
    );
  }
}
