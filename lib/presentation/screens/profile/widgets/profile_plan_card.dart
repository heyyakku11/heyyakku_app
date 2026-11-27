import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// You-tab plan surface.
///
/// - Active Lite / Love: status card (days left + unlock counter).
/// - Otherwise: soft pink upsell with higher-tier mini-cards (hidden when
///   [upgradePlans] is empty).
class ProfilePlanCard extends StatelessWidget {
  const ProfilePlanCard({
    super.key,
    required this.currentPlan,
    required this.upgradePlans,
    required this.onSeePlans,
    this.onAskNew,
    this.onGetLove,
    this.askBackLimit,
  });

  final UserPlanResponse? currentPlan;
  final List<YakkuPlan> upgradePlans;
  final VoidCallback onSeePlans;

  /// "Ask something new" on the Love card; opens the create sheet.
  final VoidCallback? onAskNew;

  /// Upsell to Love from Lite.
  final VoidCallback? onGetLove;

  /// Ask back messages each person gets on the current plan (from the
  /// catalog); null leaves the count out of the Lite card.
  final int? askBackLimit;

  @override
  Widget build(BuildContext context) {
    final effective = effectivePlanCode(
      code: currentPlan?.code,
      isExpired: currentPlan?.isExpired ?? false,
    );
    final activePaid =
        currentPlan != null &&
        !(currentPlan!.isExpired) &&
        (effective == YakkuPlan.liteCode || effective == YakkuPlan.loveCode);

    if (activePaid) {
      return _ActivePlanStatusCard(
        plan: currentPlan!,
        askBackLimit: askBackLimit,
        onAskNew: onAskNew ?? onSeePlans,
        onGetLove: onGetLove ?? onSeePlans,
      );
    }

    if (upgradePlans.isEmpty) return const SizedBox.shrink();
    return _FreeUpsellPlanCard(
      currentPlan: currentPlan,
      upgradePlans: upgradePlans,
      onSeePlans: onSeePlans,
    );
  }
}

/// The plan the user is on. Yakku Lite is a white card with a raspberry edge
/// and the cards left to unlock; Yakku Love is a dark card with gold accents
/// and the cards unlocked so far.
class _ActivePlanStatusCard extends StatelessWidget {
  const _ActivePlanStatusCard({
    required this.plan,
    required this.askBackLimit,
    required this.onGetLove,
    required this.onAskNew,
  });

  final UserPlanResponse plan;

  /// Ask back messages each person gets on this plan; null hides the count.
  final int? askBackLimit;
  final VoidCallback onGetLove;
  final VoidCallback onAskNew;

  static const _night = Color(0xFF2A2024);

  bool get _isLove =>
      effectivePlanCode(code: plan.code, isExpired: plan.isExpired) ==
      YakkuPlan.loveCode;

  @override
  Widget build(BuildContext context) {
    final love = _isLove;
    final badgeName =
        (plan.name.trim().isNotEmpty
                ? plan.name
                : (love ? 'Yakku Love' : 'Yakku Lite'))
            .toUpperCase();
    final days = plan.daysLeft;
    final daysLabel = days == null
        ? null
        : days <= 0
        ? 'Expires today'
        : days == 1
        ? '1 day left'
        : '$days days left';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: love ? null : YakkuPalette.white,
        gradient: love
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_night, Color(0xFF1C1417)],
              )
            : null,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: love
              ? YakkuPalette.Gold.withValues(alpha: 0.22)
              : YakkuPalette.Raspberry,
          width: love ? 1 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: love ? YakkuPalette.Gold : YakkuPalette.Raspberry,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    'YOUR PLAN · $badgeName',
                    style: TextStyle(
                      color: love ? YakkuPalette.Ink : YakkuPalette.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.35,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              if (daysLabel != null)
                Text(
                  daysLabel,
                  style: TextStyle(
                    color: love
                        ? YakkuPalette.white.withValues(alpha: 0.6)
                        : YakkuPalette.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (love)
            _LoveUnlockBlock(
              unlocked: plan.cardsUnlocked,
              tickets: plan.unlockTickets,
            )
          else
            _LiteUnlockBlock(
              unlocked: plan.cardsUnlocked,
              tickets: plan.unlockTickets,
              askBackLimit: askBackLimit,
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: love ? onAskNew : onGetLove,
              style: OutlinedButton.styleFrom(
                foregroundColor: love
                    ? YakkuPalette.Gold
                    : YakkuPalette.Raspberry,
                side: BorderSide(
                  color: love ? YakkuPalette.Gold : YakkuPalette.Raspberry,
                  width: 1.5,
                ),
                shape: const StadiumBorder(),
              ),
              child: Text(
                love ? 'Ask something new' : 'Get unlimited with Yakku Love',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoveUnlockBlock extends StatelessWidget {
  const _LoveUnlockBlock({required this.unlocked, required this.tickets});

  final int unlocked;

  /// Cards this activation can unlock; null means unlimited.
  final int? tickets;

  @override
  Widget build(BuildContext context) {
    final limit = tickets;
    final suffix = limit == null
        ? (unlocked == 1
              ? '  card unlocked · unlimited'
              : '  cards unlocked · unlimited')
        : '  of $limit ${limit == 1 ? 'card' : 'cards'} unlocked';
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$unlocked',
            style: const TextStyle(
              color: YakkuPalette.Gold,
              fontSize: 34,
              height: 1,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          TextSpan(
            text: suffix,
            style: const TextStyle(
              color: YakkuPalette.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiteUnlockBlock extends StatelessWidget {
  const _LiteUnlockBlock({
    required this.unlocked,
    required this.tickets,
    required this.askBackLimit,
  });

  final int unlocked;
  /// Cards this activation can unlock, from the plan; null or 0 when the plan
  /// gives no ticket count (only the unlocked count is shown then).
  final int? tickets;
  final int? askBackLimit;

  @override
  Widget build(BuildContext context) {
    final total = tickets ?? 0;
    final hasLimit = total > 0;
    final remaining = hasLimit ? (total - unlocked).clamp(0, total) : 0;
    final limit = askBackLimit;
    final askBackLine = limit == null
        ? 'Ask back everyone'
        : 'Ask back everyone · $limit ${limit == 1 ? 'message' : 'messages'} each';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: hasLimit ? '$remaining' : '$unlocked',
                style: const TextStyle(
                  color: YakkuPalette.Ink,
                  fontSize: 34,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              TextSpan(
                text: hasLimit
                    ? ' of $total cards left to unlock'
                    : (unlocked == 1
                          ? ' card unlocked'
                          : ' cards unlocked'),
                style: const TextStyle(
                  color: YakkuPalette.Ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (hasLimit) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: i < remaining
                          ? YakkuPalette.Raspberry
                          : YakkuPalette.pillPink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 12),
        Text(
          askBackLine,
          style: const TextStyle(
            color: YakkuPalette.textSecondary,
            fontSize: 13,
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _FreeUpsellPlanCard extends StatelessWidget {
  const _FreeUpsellPlanCard({
    required this.currentPlan,
    required this.upgradePlans,
    required this.onSeePlans,
  });

  final UserPlanResponse? currentPlan;
  final List<YakkuPlan> upgradePlans;
  final VoidCallback onSeePlans;

  @override
  Widget build(BuildContext context) {
    final expiredName = (currentPlan?.name ?? '').trim();
    final badge = (currentPlan?.isExpired ?? false) && expiredName.isNotEmpty
        ? 'FREE · ${expiredName.toUpperCase()} ENDED'
        : planBadgeLabel(
            code: currentPlan?.code,
            name: currentPlan?.name,
            isExpired: currentPlan?.isExpired ?? false,
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: YakkuPalette.pinkMist,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: YakkuPalette.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                'YOUR PLAN · $badge',
                style: const TextStyle(
                  color: YakkuPalette.Raspberry,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.35,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'See what they won’t say to your face',
            style: AppTextStyles.brand(
              fontSize: 26,
              color: YakkuPalette.Ink,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FeaturePill(
                icon: FontAwesomeIcons.comment,
                label: 'Every reason',
              ),
              _FeaturePill(
                icon: FontAwesomeIcons.arrowRotateLeft,
                label: 'Ask back everyone',
              ),
              _FeaturePill(
                icon: FontAwesomeIcons.penToSquare,
                label: 'Options others added',
              ),
            ],
          ),
          // The plan cards add 16px above themselves for their top badges.
          const SizedBox(height: 2),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < upgradePlans.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: _PlanMiniCard(plan: upgradePlans[i])),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onSeePlans,
              style: FilledButton.styleFrom(
                backgroundColor: YakkuPalette.Raspberry,
                foregroundColor: YakkuPalette.white,
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'See plans',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final FaIconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(icon, size: 14, color: YakkuPalette.Raspberry),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: YakkuPalette.Ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanMiniCard extends StatelessWidget {
  const _PlanMiniCard({required this.plan});

  final YakkuPlan plan;

  @override
  Widget build(BuildContext context) {
    final isLove = plan.isLove;

    // Lite: raspberry gradient. Love: dark gradient with gold accents.
    final gradient = isLove
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF342A2F), YakkuPalette.Ink],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFDC4A7E),
              YakkuPalette.Raspberry,
              Color(0xFFA81F4F),
            ],
            stops: [0, 0.45, 1],
          );
    final border = isLove
        ? YakkuPalette.Gold.withValues(alpha: 0.45)
        : YakkuPalette.Blush.withValues(alpha: 0.45);
    final titleColor = YakkuPalette.white;
    final detailColor = isLove
        ? YakkuPalette.white.withValues(alpha: 0.65)
        : YakkuPalette.white.withValues(alpha: 0.82);
    final priceColor = isLove ? YakkuPalette.Gold : YakkuPalette.white;

    return Padding(
      // Room for the badge that sits half outside the card's top edge.
      padding: const EdgeInsets.only(top: 16),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  plan.detailLine,
                  style: TextStyle(
                    color: detailColor,
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 14),
                Text(
                  plan.formattedPrice,
                  style: TextStyle(
                    color: priceColor,
                    fontSize: 32,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -16,
            left: 14,
            child: _PlanBadge(
              label: isLove ? 'Best value' : 'Popular',
              isLove: isLove,
            ),
          ),
        ],
      ),
    );
  }
}

/// The pill on a plan card's top edge: white with a raspberry outline for
/// "Popular", gold for "Best value".
class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.label, required this.isLove});

  final String label;
  final bool isLove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isLove ? YakkuPalette.Gold : YakkuPalette.white,
        borderRadius: BorderRadius.circular(999),
        border: isLove
            ? null
            : Border.all(color: YakkuPalette.Raspberry, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Text(
          label,
          style: TextStyle(
            color: isLove ? YakkuPalette.Ink : YakkuPalette.Raspberry,
            fontSize: 13.5,
            height: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
