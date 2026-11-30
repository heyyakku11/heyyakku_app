import 'package:flutter/material.dart';
import 'package:yakku/core/constants/app_radii.dart';
import 'package:yakku/core/theme/app_fonts.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Lite is blush with a raspberry check; Love is charcoal with a gold check.
enum AppPlanStatusKind { lite, love }

/// Pill under a question while a Lite or Love plan is active and this card
/// is still locked. Null when the chip should stay hidden.
({AppPlanStatusKind kind, String label})? planStatusChip(AskBackAccess access) {
  if (access.unlocked || access.planExpired || access.paused) return null;

  final love = access.planCode == YakkuPlan.loveCode;
  final lite = access.planCode == YakkuPlan.liteCode;
  if (!love && !lite) return null;

  final fallback = love ? 'Yakku Love' : 'Yakku Lite';
  final name = access.planName.trim().isEmpty
      ? fallback
      : access.planName.trim();
  final ends = access.planExpiresAt;

  if (love) {
    if (ends != null && _wholeDaysLeft(ends) == 0) return null;
    final till = ends == null
        ? 'every card'
        : 'every card till ${_shortDate(ends)}';
    return (kind: AppPlanStatusKind.love, label: '$name · $till');
  }

  final parts = <String>[name];
  final tickets = access.ticketsLeft;
  if (tickets != null) {
    parts.add(tickets == 1 ? '1 card left' : '$tickets cards left');
  }
  if (ends != null) {
    final days = _wholeDaysLeft(ends);
    if (days == 0) return null;
    parts.add(days == 1 ? '1 day' : '$days days');
  }
  return (kind: AppPlanStatusKind.lite, label: parts.join(' · '));
}

/// Whole days until [end]. Zero once the moment has passed.
int _wholeDaysLeft(DateTime end) {
  final utc = end.toUtc();
  final now = DateTime.now().toUtc();
  if (!utc.isAfter(now)) return 0;
  final seconds = utc.difference(now).inSeconds;
  return (seconds / Duration.secondsPerDay).ceil();
}

const _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _shortDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]}';
}

/// Stadium status pill for an active Yakku Lite or Yakku Love plan.
class AppPlanStatusChip extends StatelessWidget {
  const AppPlanStatusChip({super.key, required this.kind, required this.label});

  final AppPlanStatusKind kind;
  final String label;

  bool get _love => kind == AppPlanStatusKind.love;

  @override
  Widget build(BuildContext context) {
    final ink = _love ? YakkuPalette.Ink : YakkuPalette.white;
    final mark = _love ? YakkuPalette.Gold : YakkuPalette.Raspberry;
    final labelColor = _love ? YakkuPalette.Gold : YakkuPalette.Raspberry;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _love ? YakkuPalette.charcoal : YakkuPalette.pillPink,
        borderRadius: BorderRadius.circular(999),
        border: _love
            ? null
            : Border.all(color: YakkuPalette.Raspberry, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
              child: SizedBox(
                width: 18,
                height: 18,
                child: Center(
                  child: Icon(Icons.check_rounded, size: 13, color: ink),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small gold plan chip under a question after unlock / payment.
///
/// e.g. "Unlocked · This card", "Yakku Lite · 2 cards left · 7 days".
class AppPlanChip extends StatelessWidget {
  const AppPlanChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: YakkuPalette.Gold,
        borderRadius: BorderRadius.circular(AppRadii.tag),
      ),
      child: Text(
        label,
        style: AppTextStyles.small.copyWith(
          color: YakkuPalette.Ink,
          fontWeight: AppFontWeights.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}
