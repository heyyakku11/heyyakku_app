import 'package:flutter/material.dart';
import 'package:yakku/core/payments/payment_flow_controller.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/payments/payment_models.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/payments/payment_flow_surfaces.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/widgets/yakku_plans_sheet.dart';

/// What the user bought from the "Keep talking" sheet.
enum ChatPurchaseKind {
  /// A +3 / +5 pack for this one chat. The plan is untouched.
  topUp,

  /// Yakku Lite or Yakku Love. The card still has to be unlocked for this chat.
  plan,
}

/// The result of [showChatKeepTalking]: what was paid for.
class ChatPurchase {
  const ChatPurchase({required this.kind, required this.plan});

  final ChatPurchaseKind kind;

  /// The pack or plan that was paid for.
  final YakkuPlan plan;
}

/// Opens the one sheet an asker sees when this chat's asks are used up:
/// Yakku Love and Yakku Lite (the past plan marked "Buy again") above the
/// +3 / +5 packs for this chat.
///
/// Only the offers that apply are shown: plans when [canUpgrade], packs when
/// [canTopUp]. Returns what was paid for after the backend confirms the
/// payment, or null when the user closed the sheet or did not pay.
Future<ChatPurchase?> showChatKeepTalking(
  BuildContext context, {
  required String conversationId,
  required String contentType,
  String? contentId,
  required List<AskBackTopUpOption> topUps,
  required bool canTopUp,
  required bool canUpgrade,
}) async {
  final picked = await showModalBottomSheet<_Picked>(
    context: context,
    backgroundColor: YakkuPalette.cream,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => ChatKeepTalkingSheet(
      conversationId: conversationId,
      contentType: contentType,
      contentId: contentId,
      topUps: canTopUp ? topUps : const <AskBackTopUpOption>[],
      canUpgrade: canUpgrade,
    ),
  );
  if (picked == null || !context.mounted) return null;

  final plan = picked.plan;
  // A top-up has its own success screen, shown by the chat once the new asks
  // are on the conversation, so the generic dialog is skipped.
  final success = plan.isConversationTopUp
      ? const PaymentSuccessCopy.silent()
      : null;
  final paid = await completeOrderPayment(
    context,
    picked.order,
    contentType: plan.isConversationTopUp ? null : contentType,
    contentId: plan.isConversationTopUp ? null : contentId,
    success: success,
  );
  if (!paid) return null;
  return ChatPurchase(
    kind: plan.isConversationTopUp
        ? ChatPurchaseKind.topUp
        : ChatPurchaseKind.plan,
    plan: plan,
  );
}

class _Picked {
  const _Picked(this.plan, this.order);

  final YakkuPlan plan;
  final CreatePaymentOrderResponse order;
}

/// Which plans the sheet offers for the user's current plan.
///
/// Lite and Love are offered only when the backend would accept the purchase:
/// not the plan that is active now, and never Lite over an active Love. A plan
/// that already ended is offered again with [pastPlanCode] set to its code.
class ChatPlanOffers {
  const ChatPlanOffers({required this.plans, required this.pastPlanCode});

  /// Love first, then Lite.
  final List<YakkuPlan> plans;

  /// Code of the plan the user had before (ended), when it was Lite or Love.
  final String? pastPlanCode;

  factory ChatPlanOffers.resolve({
    required List<YakkuPlan> catalog,
    required String? currentCode,
    required bool currentExpired,
    required bool canUpgrade,
  }) {
    final effective = effectivePlanCode(
      code: currentCode,
      isExpired: currentExpired,
    );
    final offers = <YakkuPlan>[];
    if (canUpgrade) {
      for (final plan in catalog) {
        if (!plan.isSubscriptionUpgrade || plan.priceMinor <= 0) continue;
        if (!canPurchasePlan(plan: plan, effectiveCode: effective)) continue;
        offers.add(plan);
      }
      // Love above Lite, as in the design.
      offers.sort(
        (a, b) => YakkuPlan.sortKey(b.code).compareTo(YakkuPlan.sortKey(a.code)),
      );
    }
    final past = currentExpired &&
            (currentCode == YakkuPlan.liteCode ||
                currentCode == YakkuPlan.loveCode)
        ? currentCode
        : null;
    return ChatPlanOffers(plans: offers, pastPlanCode: past);
  }
}

class ChatKeepTalkingSheet extends StatefulWidget {
  const ChatKeepTalkingSheet({
    super.key,
    required this.conversationId,
    required this.contentType,
    required this.topUps,
    required this.canUpgrade,
    this.contentId,
  });

  final String conversationId;
  final String contentType;
  final String? contentId;
  final List<AskBackTopUpOption> topUps;
  final bool canUpgrade;

  @override
  State<ChatKeepTalkingSheet> createState() => _ChatKeepTalkingSheetState();
}

class _ChatKeepTalkingSheetState extends State<ChatKeepTalkingSheet> {
  bool _loading = true;
  bool _buying = false;
  ChatPlanOffers _offers = const ChatPlanOffers(plans: [], pastPlanCode: null);
  YakkuPlan? _pickedPack;

  List<YakkuPlan> get _packs => [
    for (final option in widget.topUps) option.toPlan(),
  ]..sort((a, b) => a.priceMinor.compareTo(b.priceMinor));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final plans = AppScope.of(context).plans;
    if (widget.canUpgrade && plans.catalog.isEmpty) {
      await plans.refresh();
      if (!mounted) return;
    }
    _resolve();
    // Refresh in the background so the past plan and prices are current.
    if (widget.canUpgrade) {
      plans.refresh().then((_) {
        if (mounted) _resolve();
      });
    }
  }

  void _resolve() {
    final store = AppScope.of(context).plans;
    final current = store.currentPlan;
    final packs = _packs;
    setState(() {
      _loading = false;
      _offers = ChatPlanOffers.resolve(
        catalog: store.catalog,
        currentCode: current?.code,
        currentExpired: current?.isExpired ?? false,
        canUpgrade: widget.canUpgrade,
      );
      _pickedPack ??= packs.isEmpty ? null : packs.first;
    });
  }

  Future<void> _buy(YakkuPlan plan) async {
    if (_buying) return;
    final scope = AppScope.of(context);
    setState(() => _buying = true);
    final started = await scope.paymentFlow.createOrder(
      plan: plan,
      contentType: widget.contentType,
      contentId: widget.contentId,
      conversationId: widget.conversationId,
    );
    if (!mounted) return;
    if (started is PaymentOrderStartSuccess) {
      Navigator.of(context).pop(_Picked(plan, started.order));
      return;
    }
    setState(() => _buying = false);
    if (started is PaymentOrderStartFailure && !started.isBusy) {
      await showPaymentOutcomeDialog(
        context,
        kind: PaymentOutcomeKind.failure,
        title: 'Could not start payment',
        message: started.message,
      );
    }
  }

  bool get _plansOffered => _offers.plans.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final packs = _packs;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: YakkuPalette.sheetHandle,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_plansOffered)
              ..._combined(packs)
            else if (packs.isNotEmpty)
              ..._packsOnly(packs)
            else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'Nothing to add to this chat right now.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: YakkuPalette.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      key: const ValueKey('keep-talking-title'),
      style: AppTextStyles.brand(fontSize: 24, color: YakkuPalette.Ink),
    );
  }

  /// Plans first, then the packs for this chat: "Ask back without limits".
  List<Widget> _combined(List<YakkuPlan> packs) {
    return [
      _title('Ask back without limits'),
      const SizedBox(height: 14),
      for (final plan in _offers.plans) ...[
        _PlanOfferCard(
          plan: plan,
          buyAgain: plan.code == _offers.pastPlanCode,
          busy: _buying,
          onBuy: () => _buy(plan),
        ),
        const SizedBox(height: 12),
      ],
      if (packs.isNotEmpty) ...[
        const SizedBox(height: 4),
        const _OrDivider(),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < packs.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _PackTile(
                  plan: packs[i],
                  selected: false,
                  showRadio: false,
                  onTap: _buying ? null : () => _buy(packs[i]),
                ),
              ),
            ],
          ],
        ),
      ],
      const SizedBox(height: 14),
      const _Footnote("One-time payment. Doesn't renew."),
    ];
  }

  /// Only the packs apply (no plan can be bought): "Keep the chat going".
  List<Widget> _packsOnly(List<YakkuPlan> packs) {
    final picked = _pickedPack ?? packs.first;
    final count = picked.askBackMessageLimit ?? 0;
    return [
      Center(
        child: Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0xFFFFE0E8),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.reply_rounded,
            color: YakkuPalette.Raspberry,
            size: 24,
          ),
        ),
      ),
      const SizedBox(height: 14),
      Center(child: _title('Keep the chat going')),
      const SizedBox(height: 18),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < packs.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _PackTile(
                  plan: packs[i],
                  selected: packs[i].code == picked.code,
                  showRadio: true,
                  onTap: _buying
                      ? null
                      : () => setState(() => _pickedPack = packs[i]),
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        key: const ValueKey('keep-talking-buy'),
        onPressed: _buying ? null : () => _buy(picked),
        style: FilledButton.styleFrom(
          backgroundColor: YakkuPalette.primary,
          foregroundColor: YakkuPalette.white,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
        ),
        child: _buying
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : Text(
                'Add $count asks \u00B7 ${picked.formattedPrice}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
      const SizedBox(height: 12),
      const _Footnote('Only for this chat.'),
    ];
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: YakkuPalette.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(color: YakkuPalette.roseBorder, thickness: 1, height: 1),
    );
    return const Row(
      children: [
        line,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or just top up this chat',
            style: TextStyle(
              color: YakkuPalette.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        line,
      ],
    );
  }
}

/// One +N asks pack. In the combined sheet a tap buys it; in the packs-only
/// sheet it selects it (radio) and the button below buys.
class _PackTile extends StatelessWidget {
  const _PackTile({
    required this.plan,
    required this.selected,
    required this.showRadio,
    required this.onTap,
  });

  final YakkuPlan plan;
  final bool selected;
  final bool showRadio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final count = plan.askBackMessageLimit ?? 0;
    return Material(
      color: YakkuPalette.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? YakkuPalette.Raspberry : YakkuPalette.roseBorder,
          width: selected ? 2 : 1.2,
        ),
      ),
      child: InkWell(
        key: ValueKey('pack-${plan.code}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '+$count asks',
                      style: const TextStyle(
                        color: YakkuPalette.Ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (showRadio)
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      size: 22,
                      color: selected
                          ? YakkuPalette.Raspberry
                          : YakkuPalette.roseBorder,
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                showRadio ? 'in this chat' : 'this chat only',
                style: const TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                plan.formattedPrice,
                style: const TextStyle(
                  color: YakkuPalette.Ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A Lite or Love offer: name and price, what it gives, and one buy button.
class _PlanOfferCard extends StatelessWidget {
  const _PlanOfferCard({
    required this.plan,
    required this.buyAgain,
    required this.busy,
    required this.onBuy,
  });

  final YakkuPlan plan;
  final bool buyAgain;
  final bool busy;
  final VoidCallback onBuy;

  List<String> get _lines {
    final days = plan.durationDays;
    final tickets = plan.unlockTickets;
    final limit = plan.askBackMessageLimit;
    if (plan.isLove) {
      return [
        'Unlimited asks with everyone',
        days == null ? 'Unlimited cards' : 'Unlimited cards for $days days',
        'Every reason and option, every card',
      ];
    }
    return [
      limit == null ? 'Unlimited asks per person' : '$limit asks per person',
      tickets == null
          ? 'Every card'
          : days == null
          ? '$tickets cards'
          : '$tickets cards in $days days',
      'Every reason and option',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final love = plan.isLove;
    final gold = YakkuPalette.Gold;
    final background = love
        ? const [Color(0xFF3A2C31), Color(0xFF1C1417)]
        : const [Color(0xFFE85C88), Color(0xFFB62459)];
    final priceColor = love ? gold : YakkuPalette.white;
    return Container(
      key: ValueKey('offer-${plan.code}'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: background,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  plan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: YakkuPalette.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (buyAgain) ...[
                const SizedBox(width: 8),
                Container(
                  key: ValueKey('buy-again-${plan.code}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Buy again',
                    style: TextStyle(
                      color: YakkuPalette.Ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                plan.formattedPrice,
                style: TextStyle(
                  color: priceColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final line in _lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(Icons.check_rounded, size: 16, color: priceColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        color: YakkuPalette.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          FilledButton(
            key: ValueKey('buy-${plan.code}'),
            onPressed: busy ? null : onBuy,
            style: FilledButton.styleFrom(
              backgroundColor: YakkuPalette.white,
              foregroundColor: YakkuPalette.Ink,
              disabledBackgroundColor: YakkuPalette.white.withValues(
                alpha: 0.6,
              ),
              minimumSize: const Size.fromHeight(50),
              shape: const StadiumBorder(),
            ),
            child: Text(
              love
                  ? 'Go unlimited \u00B7 ${plan.formattedPrice}'
                  : '${buyAgain ? 'Buy again' : 'Get ${plan.name}'} \u00B7 ${plan.formattedPrice}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
