import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yakku/core/payments/checkout_user_messages.dart';
import 'package:yakku/core/payments/payment_confirm_result.dart';
import 'package:yakku/core/payments/payment_flow_controller.dart';
import 'package:yakku/core/payments/pending_purchase_intent.dart';
import 'package:yakku/core/payments/razorpay_checkout_service.dart';
import 'package:yakku/core/router/app_routes.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/payments/payment_models.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/payments/entitlement_refresh.dart';
import 'package:yakku/presentation/payments/payment_flow_surfaces.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';

/// Opens the plans sheet backed by `GET /api/v1/plans`.
///
/// Returns true only after backend verify reports Paid. Buying requires a
/// signed-in registered user; signed-out users are sent to sign-up with their
/// intended plan preserved.
///
/// Authenticated buy creates `POST /api/v1/payments/orders`, opens Razorpay
/// Checkout, then verifies via `POST /api/v1/payments/verify` (with bounded
/// status polling). Checkout success alone does not grant entitlement.
///
/// Pass [contentType] / [contentId] (`poll`|`check`) to include the permanent
/// `this_card` SKU for that card — unless the card is already unlocked (not
/// paused). Pass [includeThisCard] to force include/exclude when the caller
/// already knows access.
///
/// Pass [conversationId] with [topUpPlans] to open top-up mode instead: only
/// the message packs for that chat are offered, and the user's plan is left
/// alone.
Future<bool> showYakkuPlans(
  BuildContext context, {
  String? contentType,
  String? contentId,
  bool? includeThisCard,
  String? initialPlanCode,
  YakkuPlansScenario? scenario,
  int? lockedCount,
  String? conversationId,
  List<YakkuPlan> topUpPlans = const <YakkuPlan>[],
}) async {
  final order = await showModalBottomSheet<CreatePaymentOrderResponse>(
    context: context,
    backgroundColor: YakkuPalette.cream,
    isScrollControlled: true,
    useSafeArea: true,
    // One smooth motion on open (a bit slower); quicker dismiss.
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 560),
      reverseDuration: Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeOut,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => YakkuPlansSheet(
      contentType: contentType,
      contentId: contentId,
      includeThisCardOverride: includeThisCard,
      initialPlanCode: initialPlanCode,
      scenario: scenario,
      lockedCount: lockedCount,
      conversationId: conversationId,
      topUpPlans: topUpPlans,
    ),
  );
  if (order == null) return false;
  if (!context.mounted) return false;
  return completeOrderPayment(
    context,
    order,
    contentType: contentType,
    contentId: contentId,
  );
}

/// Runs Checkout for an order the backend already created, then confirms it.
///
/// Returns true only after backend verify reports Paid. [success] replaces the
/// wording of the success dialog (for example "3 asks added").
Future<bool> completeOrderPayment(
  BuildContext context,
  CreatePaymentOrderResponse order, {
  String? contentType,
  String? contentId,
  PaymentSuccessCopy? success,
}) async {
  final scope = AppScope.of(context);
  if (scope.paymentFlow.isBusy) {
    AppToast.show('A payment is already in progress.');
    return false;
  }

  final dismissOpening = showPaymentProgressDialog(
    context,
    message: 'Opening payment…',
  );

  void onCheckoutChanged() {
    if (!scope.razorpayCheckout.isOpening) {
      dismissOpening();
    }
  }

  scope.razorpayCheckout.addListener(onCheckoutChanged);
  RazorpayCheckoutResult result;
  try {
    result = await scope.paymentFlow.openCheckout(
      order,
      contact: scope.authController.phoneNumber,
    );
  } catch (error) {
    dismissOpening();
    if (context.mounted) {
      await showPaymentOutcomeDialog(
        context,
        kind: PaymentOutcomeKind.failure,
        title: 'Could not open payment',
        message: CheckoutUserMessages.forOpenFailure(error),
      );
    }
    return false;
  } finally {
    scope.razorpayCheckout.removeListener(onCheckoutChanged);
    dismissOpening();
  }

  if (result is RazorpayCheckoutFailure) {
    if (!context.mounted) return false;
    // Capture may have succeeded even if Checkout reported cancel/error.
    final dismissChecking = showPaymentProgressDialog(
      context,
      message: 'Checking payment…',
    );
    PaymentConfirmResult reconciled;
    try {
      reconciled = await scope.paymentFlow.reconcileAfterCheckoutClosed(
        orderId: result.internalOrderId ?? order.orderId,
      );
    } finally {
      dismissChecking();
    }

    if (reconciled is PaymentConfirmFulfilled) {
      if (context.mounted) {
        await presentPaymentConfirmOutcome(
          context,
          reconciled,
          success: success,
        );
      }
      await _refreshEntitlementsAfterFulfillment(
        scope,
        fulfilled: reconciled,
        contentType: contentType,
        contentId: contentId,
      );
      return true;
    }

    if (result.isCancelled) {
      // Stay quiet when the user backed out and backend is not Paid.
      return false;
    }

    if (context.mounted) {
      final checkoutMsg = CheckoutUserMessages.forCheckoutResult(result);
      final pending = reconciled is PaymentConfirmPending;
      final backendMsg = switch (reconciled) {
        PaymentConfirmPending(:final message) => message,
        PaymentConfirmFailed(:final message) => message,
        PaymentConfirmFulfilled() => null,
      };
      final message =
          checkoutMsg ?? backendMsg ?? 'Payment failed. Please try again.';
      final retry = await showPaymentOutcomeDialog(
        context,
        kind: pending ? PaymentOutcomeKind.pending : PaymentOutcomeKind.failure,
        title: pending ? 'Payment not completed' : 'Payment failed',
        message: message,
        primaryLabel: pending ? 'Close' : 'OK',
        retryLabel: pending ? 'Check again' : null,
      );
      if (retry && context.mounted) {
        return _retryPendingStatus(
          context,
          success: success,
          scope: scope,
          orderId: result.internalOrderId ?? order.orderId,
          contentType: contentType,
          contentId: contentId,
        );
      }
    }
    return false;
  }

  if (result is! RazorpayCheckoutSuccess) return false;
  if (!context.mounted) return false;

  final dismissConfirming = showPaymentProgressDialog(
    context,
    message: 'Confirming payment…',
  );
  PaymentConfirmResult confirmed;
  try {
    confirmed = await scope.paymentFlow.confirmCheckoutSuccess(result);
  } finally {
    dismissConfirming();
  }

  if (!context.mounted) return false;

  if (confirmed is PaymentConfirmFulfilled) {
    await presentPaymentConfirmOutcome(context, confirmed, success: success);
    await _refreshEntitlementsAfterFulfillment(
      scope,
      fulfilled: confirmed,
      contentType: contentType,
      contentId: contentId,
    );
    return true;
  }

  final retry = await presentPaymentConfirmOutcome(context, confirmed);
  if (retry && context.mounted) {
    return _retryPendingStatus(
      context,
      success: success,
      scope: scope,
      orderId: confirmed is PaymentConfirmPending
          ? confirmed.orderId
          : (result.internalOrderId ?? order.orderId),
      contentType: contentType,
      contentId: contentId,
    );
  }
  return false;
}

Future<bool> _retryPendingStatus(
  BuildContext context, {
  required AppScope scope,
  required String orderId,
  String? contentType,
  String? contentId,
  PaymentSuccessCopy? success,
}) async {
  if (orderId.isEmpty) return false;
  final dismiss = showPaymentProgressDialog(
    context,
    message: 'Checking payment…',
  );
  PaymentConfirmResult result;
  try {
    result = await scope.paymentFlow.refreshOrderStatus(orderId);
  } finally {
    dismiss();
  }
  if (!context.mounted) return false;

  if (result is PaymentConfirmFulfilled) {
    await presentPaymentConfirmOutcome(context, result, success: success);
    await _refreshEntitlementsAfterFulfillment(
      scope,
      fulfilled: result,
      contentType: contentType,
      contentId: contentId,
    );
    return true;
  }

  await presentPaymentConfirmOutcome(context, result);
  return false;
}

Future<void> _refreshEntitlementsAfterFulfillment(
  AppScope scope, {
  required PaymentConfirmFulfilled fulfilled,
  String? contentType,
  String? contentId,
}) {
  return EntitlementRefresh.afterFulfillment(
    userRemote: scope.userRemote,
    plans: scope.plans,
    personalityCards: scope.personalityCards,
    askBack: scope.askBack,
    askBackInbox: scope.askBackInbox,
    contentType: fulfilled.contentType ?? contentType,
    contentId: fulfilled.contentId ?? contentId,
  );
}

/// Opens top-up mode for one conversation whose message budget is used up.
/// Returns true only after backend verify reports Paid; the caller then reloads
/// the chat. Top-ups never change the user's plan.
Future<bool> showConversationTopUp(
  BuildContext context, {
  required String conversationId,
  required List<AskBackTopUpOption> options,
}) {
  return showYakkuPlans(
    context,
    conversationId: conversationId,
    topUpPlans: [for (final option in options) option.toPlan()],
  );
}

/// Where the plans sheet was opened from. It only changes the heading and the
/// line under it; the plans, table and payment are the same everywhere.
enum YakkuPlansScenario {
  /// Reasons on a card are locked ("8 more reasons are waiting.").
  reasons,

  /// Answers other people added are locked.
  answers,

  /// The user wants to talk to the person who answered.
  askBack,

  /// Opened from the profile, with no card in mind.
  general,
}

/// Purchasable plans from the backend catalog, with a comparison table.
class YakkuPlansSheet extends StatefulWidget {
  const YakkuPlansSheet({
    super.key,
    this.contentType,
    this.contentId,
    this.includeThisCardOverride,
    this.initialPlanCode,
    this.scenario,
    this.lockedCount,
    this.conversationId,
    this.topUpPlans = const <YakkuPlan>[],
  });

  final String? contentType;
  final String? contentId;

  /// When set, skips the card-access lookup for whether to offer `this_card`.
  final bool? includeThisCardOverride;

  final String? initialPlanCode;

  /// Picks the heading. Null: a card is in context ? "See what they really
  /// think" : the profile heading.
  final YakkuPlansScenario? scenario;

  /// How many reasons / answers are waiting behind the lock.
  final int? lockedCount;

  /// Top-up mode: the chat that receives the messages.
  final String? conversationId;

  /// Top-up mode: the message packs for [conversationId], from the chat detail.
  final List<YakkuPlan> topUpPlans;

  bool get hasCardContext =>
      contentType != null &&
      contentType!.isNotEmpty &&
      contentId != null &&
      contentId!.isNotEmpty;

  /// Only the packs for one chat are offered; no plans, no card lookup.
  bool get isTopUpMode => conversationId?.isNotEmpty ?? false;

  @override
  State<YakkuPlansSheet> createState() => _YakkuPlansSheetState();
}

class _YakkuPlansSheetState extends State<YakkuPlansSheet> {
  bool _loading = true;
  bool _purchasing = false;
  String? _error;
  List<YakkuPlan> _plans = const [];
  UserPlanResponse? _currentPlan;
  YakkuPlan? _picked;

  String get _effectiveCode => effectivePlanCode(
    code: _currentPlan?.code,
    isExpired: _currentPlan?.isExpired ?? false,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  /// Shows the plans saved on the device straight away, and refreshes them
  /// from the API in the background. The API result goes into the saved copy
  /// first; this sheet only ever reads the saved copy.
  Future<void> _load() async {
    if (widget.isTopUpMode) {
      // Top-up packs come with the chat detail; nothing to fetch here.
      setState(() {
        _loading = false;
        _error = null;
        _plans = widget.topUpPlans;
        _picked = widget.topUpPlans.isEmpty ? null : widget.topUpPlans.first;
      });
      return;
    }
    final plans = AppScope.of(context).plans;
    final hadSaved = plans.catalog.isNotEmpty;
    setState(() {
      _loading = !hadSaved;
      _error = null;
    });

    final refresh = plans.refresh();
    if (!hadSaved) {
      await refresh;
      if (!mounted) return;
      if (plans.catalog.isEmpty) {
        setState(() {
          _loading = false;
          _error = 'Could not load plans. Try again.';
          _plans = const [];
          _picked = null;
        });
        return;
      }
    }

    final includeThisCard = await _resolveIncludeThisCard();
    if (!mounted) return;
    _showSavedPlans(includeThisCard);

    if (hadSaved) {
      await refresh;
      if (!mounted) return;
      _showSavedPlans(includeThisCard);
    }
  }

  /// Offer this_card only for locked (or paused) cards. An active unlock must
  /// not re-sell permanent access for the same card.
  Future<bool> _resolveIncludeThisCard() async {
    var includeThisCard =
        widget.includeThisCardOverride ?? widget.hasCardContext;
    if (includeThisCard && widget.includeThisCardOverride == null) {
      try {
        final access = await AppScope.of(
          context,
        ).askBack.getCardAccess(widget.contentType!, widget.contentId!);
        if (access.unlocked && !access.paused) {
          includeThisCard = false;
        }
      } catch (_) {
        // Keep this_card candidate; buy still fails server-side if unlocked.
      }
    }
    return includeThisCard;
  }

  /// Builds the offers from the plans saved on the device.
  void _showSavedPlans(bool includeThisCard) {
    final store = AppScope.of(context).plans;
    final current = store.currentPlan;
    final offers = purchasablePlansForSheet(
      catalog: store.catalog,
      includeThisCard: includeThisCard,
    );
    final effective = effectivePlanCode(
      code: current?.code,
      isExpired: current?.isExpired ?? false,
    );

    // A refresh keeps the plan the user already picked, if it is still offered.
    YakkuPlan? picked;
    final previous = _picked;
    if (previous != null) {
      for (final plan in offers) {
        if (plan.code == previous.code) picked = plan;
      }
    }

    setState(() {
      _loading = false;
      _error = null;
      _plans = offers;
      _currentPlan = current;
      _picked = picked ?? _defaultPick(offers, effective);
    });
  }

  YakkuPlan? _defaultPick(List<YakkuPlan> offers, String effectiveCode) {
    if (offers.isEmpty) return null;
    final preferredCode = widget.initialPlanCode;
    if (preferredCode != null) {
      for (final plan in offers) {
        if (plan.code == preferredCode &&
            canPurchasePlan(plan: plan, effectiveCode: effectiveCode)) {
          return plan;
        }
      }
    }
    for (final plan in offers) {
      if (plan.isLite &&
          canPurchasePlan(plan: plan, effectiveCode: effectiveCode)) {
        return plan;
      }
    }
    for (final plan in offers) {
      if (canPurchasePlan(plan: plan, effectiveCode: effectiveCode)) {
        return plan;
      }
    }
    return offers.first;
  }

  PlanPurchaseAvailability _availability(YakkuPlan plan) {
    return planPurchaseAvailability(plan: plan, effectiveCode: _effectiveCode);
  }

  String _buttonLabel(YakkuPlan plan) {
    return switch (_availability(plan)) {
      PlanPurchaseAvailability.available => plan.purchaseButtonLabel,
      PlanPurchaseAvailability.current => 'Current plan',
      PlanPurchaseAvailability.downgrade => 'Downgrade not available',
      PlanPurchaseAvailability.unavailable => 'Not available',
    };
  }

  Future<void> _onBuy() async {
    final plan = _picked;
    if (plan == null || _purchasing) return;
    if (!canPurchasePlan(plan: plan, effectiveCode: _effectiveCode)) return;

    final scope = AppScope.of(context);
    if (!scope.authController.isLoggedIn) {
      final router = GoRouter.of(context);
      await scope.pendingPurchase.save(
        PendingPurchaseIntent(
          planCode: plan.code,
          planName: plan.name,
          savedAt: DateTime.now().toUtc(),
          contentType: widget.contentType,
          contentId: widget.contentId,
        ),
      );
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
      AppToast.show('Sign in to continue with ${plan.name}');
      router.go(AppRoutes.signUp);
      return;
    }

    setState(() => _purchasing = true);
    final started = await scope.paymentFlow.createOrder(
      plan: plan,
      contentType: widget.contentType,
      contentId: widget.contentId,
      conversationId: widget.conversationId,
    );
    if (!mounted) return;

    if (started is PaymentOrderStartFailure) {
      setState(() => _purchasing = false);
      if (!started.isBusy && mounted) {
        await showPaymentOutcomeDialog(
          context,
          kind: PaymentOutcomeKind.failure,
          title: 'Could not start payment',
          message: started.message,
        );
      }
      return;
    }

    if (started is PaymentOrderStartSuccess) {
      Navigator.of(context).pop(started.order);
      return;
    }

    setState(() => _purchasing = false);
  }

  /// Heading and the line under it, by where the sheet was opened from.
  ({String title, String? subtitle}) get _copy {
    if (widget.isTopUpMode) {
      return (
        title: 'Add more messages',
        subtitle: 'For this conversation only. Your plan stays the same.',
      );
    }
    final scenario =
        widget.scenario ??
        (widget.hasCardContext ? null : YakkuPlansScenario.general);
    final count = widget.lockedCount ?? 0;
    switch (scenario) {
      case YakkuPlansScenario.reasons:
        return (
          title: 'See every reason',
          subtitle: count <= 0
              ? null
              : count == 1
              ? '1 more reason is waiting.'
              : '$count more reasons are waiting.',
        );
      case YakkuPlansScenario.answers:
        return (
          title: 'See what they really think',
          subtitle: count <= 0
              ? null
              : count == 1
              ? '1 more answer is waiting.'
              : '$count more answers are waiting.',
        );
      case YakkuPlansScenario.askBack:
        return (
          title: 'Talk to the person who sent this',
          subtitle: 'Ask back anyone. They stay anonymous.',
        );
      case YakkuPlansScenario.general:
        return (title: "See what they won't say to your face", subtitle: null);
      case null:
        return (title: 'See what they really think', subtitle: null);
    }
  }

  /// What one card costs on its own, to show what a plan saves.
  YakkuPlan? get _singleCardPlan {
    for (final plan in AppScope.of(context).plans.catalog) {
      if (plan.isThisCard && plan.priceMinor > 0) return plan;
    }
    return null;
  }

  /// The card number from which Love costs less than paying per card on Lite.
  int? get _loveBreakEven {
    YakkuPlan? lite;
    YakkuPlan? love;
    for (final plan in _plans) {
      if (plan.isLite) lite = plan;
      if (plan.isLove) love = plan;
    }
    final tickets = lite?.unlockTickets ?? 0;
    if (lite == null || love == null || tickets <= 0) return null;
    final perCard = lite.priceMinor / tickets;
    if (perCard <= 0) return null;
    final card = (love.priceMinor / perCard).floor() + 1;
    return card > tickets ? card : null;
  }

  @override
  Widget build(BuildContext context) {
    final copy = _copy;
    final subtitle =
        copy.subtitle ??
        (_currentPlan == null ? null : _currentPlanLine(_currentPlan!));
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      copy.title,
                      style: AppTextStyles.brand(
                        fontSize: 26,
                        color: YakkuPalette.Ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  color: YakkuPalette.Ink,
                  tooltip: 'Close',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: YakkuPalette.textSecondary,
                  fontSize: 14,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorState(message: _error!, onRetry: _load)
            else if (_plans.isEmpty)
              const _ErrorState(
                message: 'No plans are available right now.',
                onRetry: null,
              )
            else
              ..._content(),
          ],
        ),
      ),
    );
  }

  List<Widget> _content() {
    final single = _singleCardPlan;
    final breakEven = _loveBreakEven;
    final picked = _picked;
    final canBuy =
        !_purchasing &&
        picked != null &&
        canPurchasePlan(plan: picked, effectiveCode: _effectiveCode);
    final label = _purchasing
        ? 'Starting payment'
        : picked == null
        ? 'Select a plan'
        : _buttonLabel(picked);

    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _plans.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _PlanCard(
                  plan: _plans[i],
                  selected: _plans[i].code == picked?.code,
                  availability: _availability(_plans[i]),
                  singleCard: single,
                  onTap: () => setState(() => _picked = _plans[i]),
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      if (!widget.isTopUpMode) ...[
        _ComparisonTable(plans: _plans, picked: picked),
        const SizedBox(height: 16),
      ] else
        const SizedBox(height: 14),
      _BuyButton(
        plan: picked,
        label: label,
        enabled: canBuy,
        busy: _purchasing,
        onPressed: _onBuy,
      ),
      const SizedBox(height: 12),
      const Text(
        "One-time UPI payment · Doesn't renew · Always anonymous",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: YakkuPalette.textSecondary,
          fontSize: 12.5,
          height: 1.3,
          fontWeight: FontWeight.w500,
        ),
      ),
      if (breakEven != null) ...[
        const SizedBox(height: 3),
        Text(
          'Love works out cheaper than Lite from your ${_ordinal(breakEven)} card',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: YakkuPalette.textSecondary.withValues(alpha: 0.7),
            fontSize: 11.5,
            height: 1.3,
          ),
        ),
      ],
    ];
  }

  String _currentPlanLine(UserPlanResponse plan) {
    final badge = planBadgeLabel(
      code: plan.code,
      name: plan.name,
      isExpired: plan.isExpired,
    );
    final expires = plan.expiresAt;
    if (plan.isExpired || expires == null) {
      return 'Your plan · $badge';
    }
    final local = expires.toLocal();
    final stamp =
        '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
    return 'Your plan · $badge · ends $stamp';
  }
}

String _ordinal(int n) {
  final lastTwo = n % 100;
  if (lastTwo >= 11 && lastTwo <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}

String _money(YakkuPlan plan, int minor) {
  final major = (minor / 100).round();
  if (plan.currency.toUpperCase() == 'INR' || plan.currency.isEmpty) {
    return '₹$major';
  }
  return '${plan.currency} $major';
}

/// The colours a plan wears in the card, the table and the buy button.
class _PlanLook {
  const _PlanLook({
    required this.gradient,
    required this.accent,
    required this.tint,
    required this.tableInk,
  });

  /// Card and buy-button fill.
  final List<Color> gradient;

  /// Price, pill and check on a dark card; white on the pink ones.
  final Color accent;

  /// Selected table column background.
  final Color tint;

  /// Text colour of values in the selected table column.
  final Color tableInk;

  static const _night = Color(0xFF2A2024);

  static const lite = _PlanLook(
    gradient: [Color(0xFFE85C88), Color(0xFFB62459)],
    accent: YakkuPalette.white,
    tint: Color(0xFFFBE2EA),
    tableInk: YakkuPalette.Raspberry,
  );

  static const love = _PlanLook(
    gradient: [Color(0xFF3A2C31), Color(0xFF1C1417)],
    accent: YakkuPalette.Gold,
    tint: Color(0xFFFFF1BF),
    tableInk: Color(0xFF8A6A12),
  );

  static _PlanLook of(YakkuPlan plan) => plan.isLove ? love : lite;
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: YakkuPalette.textSecondary,
              fontSize: 14,
              height: 1.35,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 14),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}

/// One plan to pick. The chosen card stands taller than its neighbours.
/// Yakku Lite is raspberry, Yakku Love is dark, a single card is white.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.availability,
    required this.singleCard,
    required this.onTap,
  });

  final YakkuPlan plan;
  final bool selected;
  final PlanPurchaseAvailability availability;

  /// The one-card plan, used to work out what a bundle saves.
  final YakkuPlan? singleCard;
  final VoidCallback onTap;

  /// What the same cards cost bought one by one, when the plan saves money.
  int? get _compareAtMinor {
    final tickets = plan.unlockTickets;
    final single = singleCard;
    if (!plan.isLite || tickets == null || single == null) return null;
    final total = single.priceMinor * tickets;
    return total > plan.priceMinor ? total : null;
  }

  @override
  Widget build(BuildContext context) {
    final isCurrent = availability == PlanPurchaseAvailability.current;
    final compareAt = _compareAtMinor;
    final savePercent = compareAt == null
        ? null
        : (((compareAt - plan.priceMinor) / compareAt) * 100).round();

    // Card-style plans (this card, top-up packs) use the white card; they are
    // one-off purchases rather than subscriptions.
    final white = plan.isThisCard || plan.isConversationTopUp;
    final gradient = white ? null : _PlanLook.of(plan).gradient;
    final accent = plan.isLove ? YakkuPalette.Gold : YakkuPalette.white;
    final titleColor = white ? YakkuPalette.Ink : YakkuPalette.white;
    final mutedColor = white
        ? YakkuPalette.textSecondary
        : YakkuPalette.white.withValues(alpha: 0.78);
    final priceColor = white
        ? YakkuPalette.Ink
        : (plan.isLove ? YakkuPalette.Gold : YakkuPalette.white);

    final borderColor = white
        ? (selected ? YakkuPalette.Raspberry : YakkuPalette.roseBorder)
        : (plan.isLove && selected ? YakkuPalette.Gold : Colors.transparent);
    final borderWidth = white
        ? (selected ? 2.0 : 1.2)
        : (plan.isLove && selected ? 2.0 : 0.0);

    final pill = plan.isLove
        ? 'Best value'
        : (savePercent != null && savePercent > 0
              ? 'Save $savePercent%'
              : null);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      margin: EdgeInsets.symmetric(vertical: selected ? 0 : 8),
      decoration: BoxDecoration(
        color: white ? YakkuPalette.white : null,
        gradient: gradient == null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient,
              ),
        borderRadius: BorderRadius.circular(22),
        border: borderWidth > 0
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
        boxShadow: selected && !white
            ? [
                BoxShadow(
                  color:
                      (plan.isLove ? YakkuPalette.Gold : YakkuPalette.Raspberry)
                          .withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('plan-${plan.code}'),
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  plan.isThisCard ? 'This card' : plan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isCurrent
                      ? 'Current plan'
                      : (plan.isThisCard ? 'Just this one' : plan.detailLine),
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 16,
                  child: compareAt == null
                      ? null
                      : Text(
                          _money(plan, compareAt),
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: mutedColor,
                          ),
                        ),
                ),
                Text(
                  plan.formattedPrice,
                  style: TextStyle(
                    color: priceColor,
                    fontSize: 28,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (pill != null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: YakkuPalette.Gold,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            pill,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: YakkuPalette.Ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      )
                    else if (white)
                      Text(
                        plan.isConversationTopUp ? 'one-time' : 'per card',
                        style: const TextStyle(
                          color: YakkuPalette.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    const Spacer(),
                    _Radio(
                      selected: selected,
                      ring: white ? YakkuPalette.roseBorder : accent,
                      fill: white ? YakkuPalette.Raspberry : accent,
                      check: plan.isLove
                          ? YakkuPalette.Ink
                          : (white
                                ? YakkuPalette.white
                                : YakkuPalette.Raspberry),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({
    required this.selected,
    required this.ring,
    required this.fill,
    required this.check,
  });

  final bool selected;

  /// Outline while not chosen.
  final Color ring;

  /// Disc while chosen.
  final Color fill;

  /// Tick on the disc.
  final Color check;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? fill : Colors.transparent,
        border: selected ? null : Border.all(color: ring, width: 1.4),
      ),
      child: selected
          ? Icon(Icons.check_rounded, size: 15, color: check)
          : null,
    );
  }
}

class _BuyButton extends StatelessWidget {
  const _BuyButton({
    required this.plan,
    required this.label,
    required this.enabled,
    required this.busy,
    required this.onPressed,
  });

  final YakkuPlan? plan;
  final String label;
  final bool enabled;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final love = plan?.isLove ?? false;
    final foreground = love ? YakkuPalette.Gold : YakkuPalette.white;
    final gradient = love ? _PlanLook.love.gradient : _PlanLook.lite.gradient;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.45,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: love
                  ? gradient
                  : const [Color(0xFFEA6590), Color(0xFFB62459)],
            ),
            borderRadius: BorderRadius.circular(30),
            border: love
                ? Border.all(color: YakkuPalette.Gold, width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: (love ? Colors.black : YakkuPalette.Raspberry)
                    .withValues(alpha: love ? 0.25 : 0.32),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: FilledButton(
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              foregroundColor: foreground,
              disabledForegroundColor: foreground,
              shadowColor: Colors.transparent,
              elevation: 0,
              minimumSize: const Size.fromHeight(58),
              shape: const StadiumBorder(),
            ),
            child: Center(
              child: busy
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: foreground,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          love
                              ? Icons.star_rounded
                              : Icons.lock_outline_rounded,
                          size: 20,
                          color: foreground,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature({required this.title, required this.valuesFor, this.subtitle});

  final String title;
  final String? subtitle;

  /// A null `main` draws a tick (the plan includes it).
  final ({String? main, String? note}) Function(YakkuPlan plan) valuesFor;
}

/// What each plan includes. Only the chosen plan's column is highlighted.
class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({required this.plans, required this.picked});

  final List<YakkuPlan> plans;
  final YakkuPlan? picked;

  static const _rowHeight = 54.0;
  static const _headHeight = 38.0;
  static const _divider = Color(0xFFF3E8EC);

  static final _features = <_Feature>[
    _Feature(title: 'Ask back everyone', valuesFor: _tick),
    _Feature(title: 'Asks', subtitle: 'per person', valuesFor: _asksValue),
    _Feature(title: 'Cards unlocked', valuesFor: _cardsValue),
    _Feature(title: 'Every reason', valuesFor: _tick),
    _Feature(title: 'Options', subtitle: 'others added', valuesFor: _tick),
  ];

  static ({String? main, String? note}) _tick(YakkuPlan plan) =>
      (main: null, note: null);

  static ({String? main, String? note}) _asksValue(YakkuPlan plan) {
    final limit = plan.askBackMessageLimit;
    return (main: limit == null ? 'Unlimited' : '$limit', note: null);
  }

  static ({String? main, String? note}) _cardsValue(YakkuPlan plan) {
    if (plan.isThisCard) return (main: 'This one', note: null);
    final days = plan.durationDays;
    final note = days == null ? null : 'in $days days';
    final tickets = plan.unlockTickets;
    return (main: tickets == null ? 'Unlimited' : '$tickets', note: note);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: YakkuPalette.roseBorder, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: _headHeight + _rowHeight * _features.length,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 5, child: _labels()),
            for (final plan in plans) Expanded(flex: 3, child: _column(plan)),
          ],
        ),
      ),
    );
  }

  Widget _labels() {
    return Column(
      children: [
        const SizedBox(height: _headHeight),
        for (final feature in _features)
          Container(
            height: _rowHeight,
            padding: const EdgeInsets.only(left: 12),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: _divider)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    color: YakkuPalette.Ink,
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (feature.subtitle != null)
                  Text(
                    feature.subtitle!,
                    style: const TextStyle(
                      color: YakkuPalette.textSecondary,
                      fontSize: 11,
                      height: 1.2,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _column(YakkuPlan plan) {
    final selected = plan.code == picked?.code;
    final look = _PlanLook.of(plan);
    final headFill = plan.isLove ? _PlanLook._night : YakkuPalette.Raspberry;

    return Container(
      color: selected ? look.tint : null,
      child: Column(
        children: [
          Container(
            height: _headHeight,
            alignment: Alignment.center,
            color: selected ? headFill : null,
            child: Text(
              plan.shortLabel.toUpperCase(),
              style: TextStyle(
                color: selected
                    ? YakkuPalette.white
                    : YakkuPalette.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          for (final feature in _features)
            Container(
              height: _rowHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: selected
                        ? YakkuPalette.white.withValues(alpha: 0.7)
                        : _divider,
                  ),
                ),
              ),
              child: _value(plan, feature.valuesFor(plan), selected, look),
            ),
        ],
      ),
    );
  }

  Widget _value(
    YakkuPlan plan,
    ({String? main, String? note}) value,
    bool selected,
    _PlanLook look,
  ) {
    final main = value.main;
    if (main == null) {
      final fill = selected
          ? (plan.isLove ? YakkuPalette.Gold : YakkuPalette.Raspberry)
          : YakkuPalette.chipSand;
      final tick = selected
          ? (plan.isLove ? YakkuPalette.Ink : YakkuPalette.white)
          : YakkuPalette.textSecondary.withValues(alpha: 0.7);
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
        child: Icon(Icons.check_rounded, size: 15, color: tick),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          main,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? look.tableInk : YakkuPalette.Ink,
            fontSize: 14,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (value.note != null)
          Text(
            value.note!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: YakkuPalette.textSecondary,
              fontSize: 11,
              height: 1.2,
            ),
          ),
      ],
    );
  }
}
