import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/realtime/ask_back_realtime_service.dart';
import 'package:yakku/data/datasources/ask_back_remote_data_source.dart';
import 'package:yakku/data/datasources/payment_remote_data_source.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/payments/payment_models.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';
import 'package:yakku/presentation/screens/ask_back/ask_back_inbox_controller.dart';
import 'package:yakku/presentation/widgets/chat_keep_talking_sheet.dart';

import '../helpers/app_scope_fakes.dart';

const _lite = YakkuPlan(
  code: YakkuPlan.liteCode,
  name: 'Yakku Lite',
  priceMinor: 9900,
  currency: 'INR',
  durationDays: 7,
  unlockTickets: 3,
  askBackMessageLimit: 3,
);

const _love = YakkuPlan(
  code: YakkuPlan.loveCode,
  name: 'Yakku Love',
  priceMinor: 29900,
  currency: 'INR',
  durationDays: 30,
);

const _topUps = [
  AskBackTopUpOption(
    planCode: YakkuPlan.topUp19Code,
    planName: 'Top up 19',
    priceMinor: 1900,
    currency: 'INR',
    messageCount: 3,
  ),
  AskBackTopUpOption(
    planCode: YakkuPlan.topUp29Code,
    planName: 'Top up 29',
    priceMinor: 2900,
    currency: 'INR',
    messageCount: 5,
  ),
];

UserPlanResponse _plan(String code, {required bool expired}) =>
    UserPlanResponse(
      id: 'p-1',
      code: code,
      name: code == YakkuPlan.liteCode ? 'Yakku Lite' : 'Yakku Love',
      isExpired: expired,
    );

class _AskBackRemote extends Fake implements AskBackRemoteDataSource {}

class _Realtime extends Fake implements AskBackRealtime {}

class _PaymentsStub extends Fake implements PaymentRemoteDataSource {
  CreatePaymentOrderRequest? lastRequest;

  @override
  Future<CreatePaymentOrderResponse> createOrder(
    CreatePaymentOrderRequest request,
  ) async {
    lastRequest = request;
    return CreatePaymentOrderResponse(
      orderId: 'ord-1',
      razorpayOrderId: 'order_ABC',
      razorpayKeyId: 'rzp_test_123',
      amountInPaise: 1900,
      currency: 'INR',
      purchaseType: PaymentPurchaseTypes.conversationTopUp,
      planCode: request.planCode,
      planName: request.planCode,
      status: PaymentOrderStatuses.created,
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 15)),
      conversationId: request.conversationId,
    );
  }
}

Widget _host({
  required List<AskBackTopUpOption> topUps,
  required bool canUpgrade,
  UserPlanResponse? currentPlan,
  PaymentRemoteDataSource? payments,
  void Function(Object?)? onResult,
}) {
  final askBack = _AskBackRemote();
  final realtime = _Realtime();
  return testAppScope(
    askBack: askBack,
    realtime: realtime,
    inbox: AskBackInboxController(remote: askBack, realtime: realtime),
    plansCatalog: const [_lite, _love],
    currentPlan: currentPlan,
    payments: payments,
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                final result = await showModalBottomSheet<Object>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ChatKeepTalkingSheet(
                    conversationId: 'c-1',
                    contentType: 'poll',
                    contentId: 'poll-1',
                    topUps: topUps,
                    canUpgrade: canUpgrade,
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('ChatPlanOffers', () {
    List<String> codes(ChatPlanOffers offers) =>
        [for (final plan in offers.plans) plan.code];

    test('a free user is offered Love then Lite, no past plan', () {
      final offers = ChatPlanOffers.resolve(
        catalog: const [_lite, _love],
        currentCode: null,
        currentExpired: false,
        canUpgrade: true,
      );
      expect(codes(offers), [YakkuPlan.loveCode, YakkuPlan.liteCode]);
      expect(offers.pastPlanCode, isNull);
    });

    test('an ended Lite is offered again and marked as the past plan', () {
      final offers = ChatPlanOffers.resolve(
        catalog: const [_lite, _love],
        currentCode: YakkuPlan.liteCode,
        currentExpired: true,
        canUpgrade: true,
      );
      expect(codes(offers), [YakkuPlan.loveCode, YakkuPlan.liteCode]);
      expect(offers.pastPlanCode, YakkuPlan.liteCode);
    });

    test('an active Lite is offered only Love (the backend refuses a rebuy)', () {
      final offers = ChatPlanOffers.resolve(
        catalog: const [_lite, _love],
        currentCode: YakkuPlan.liteCode,
        currentExpired: false,
        canUpgrade: true,
      );
      expect(codes(offers), [YakkuPlan.loveCode]);
      expect(offers.pastPlanCode, isNull);
    });

    test('an active Love is offered nothing', () {
      final offers = ChatPlanOffers.resolve(
        catalog: const [_lite, _love],
        currentCode: YakkuPlan.loveCode,
        currentExpired: false,
        canUpgrade: true,
      );
      expect(offers.plans, isEmpty);
    });

    test('no plan is offered when a plan would not add asks', () {
      final offers = ChatPlanOffers.resolve(
        catalog: const [_lite, _love],
        currentCode: null,
        currentExpired: false,
        canUpgrade: false,
      );
      expect(offers.plans, isEmpty);
    });
  });

  group('ChatKeepTalkingSheet', () {
    testWidgets('shows Love, Lite and both packs together', (tester) async {
      await tester.pumpWidget(_host(topUps: _topUps, canUpgrade: true));
      await _open(tester);

      expect(find.text('Ask back without limits'), findsOneWidget);
      expect(find.text('Go unlimited \u00B7 \u20B9299'), findsOneWidget);
      expect(find.text('Get Yakku Lite \u00B7 \u20B999'), findsOneWidget);
      expect(find.text('or just top up this chat'), findsOneWidget);
      expect(find.text('+3 asks'), findsOneWidget);
      expect(find.text('+5 asks'), findsOneWidget);
      expect(find.byKey(const ValueKey('buy-again-yakku_lite')), findsNothing);
    });

    testWidgets('marks an ended Lite as Buy again', (tester) async {
      await tester.pumpWidget(
        _host(
          topUps: _topUps,
          canUpgrade: true,
          currentPlan: _plan(YakkuPlan.liteCode, expired: true),
        ),
      );
      await _open(tester);

      expect(find.byKey(const ValueKey('buy-again-yakku_lite')), findsOneWidget);
      expect(find.text('Buy again \u00B7 \u20B999'), findsOneWidget);
    });

    testWidgets('an active Love shows only the packs', (tester) async {
      await tester.pumpWidget(
        _host(
          topUps: _topUps,
          canUpgrade: true,
          currentPlan: _plan(YakkuPlan.loveCode, expired: false),
        ),
      );
      await _open(tester);

      expect(find.byKey(const ValueKey('offer-yakku_love')), findsNothing);
      expect(find.byKey(const ValueKey('offer-yakku_lite')), findsNothing);
      expect(find.text('Keep the chat going'), findsOneWidget);
    });

    testWidgets('without top-ups only the plans are shown', (tester) async {
      await tester.pumpWidget(
        _host(topUps: const [], canUpgrade: true),
      );
      await _open(tester);

      expect(find.text('Ask back without limits'), findsOneWidget);
      expect(find.text('or just top up this chat'), findsNothing);
      expect(find.byKey(const ValueKey('pack-top_up_19')), findsNothing);
    });

    testWidgets('packs only: pick a pack, then buy it', (tester) async {
      final payments = _PaymentsStub();
      Object? result;
      await tester.pumpWidget(
        _host(
          topUps: _topUps,
          canUpgrade: false,
          payments: payments,
          onResult: (value) => result = value,
        ),
      );
      await _open(tester);

      expect(find.text('Keep the chat going'), findsOneWidget);
      expect(find.text('Add 3 asks \u00B7 \u20B919'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('pack-top_up_29')));
      await tester.pump();
      expect(find.text('Add 5 asks \u00B7 \u20B929'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('keep-talking-buy')));
      await tester.pumpAndSettle();

      expect(payments.lastRequest?.planCode, YakkuPlan.topUp29Code);
      expect(payments.lastRequest?.conversationId, 'c-1');
      expect(result, isNotNull);
    });

    testWidgets('a pack tile in the combined sheet buys it directly', (
      tester,
    ) async {
      final payments = _PaymentsStub();
      Object? result;
      await tester.pumpWidget(
        _host(
          topUps: _topUps,
          canUpgrade: true,
          payments: payments,
          onResult: (value) => result = value,
        ),
      );
      await _open(tester);

      await tester.tap(find.byKey(const ValueKey('pack-top_up_19')));
      await tester.pumpAndSettle();

      expect(payments.lastRequest?.planCode, YakkuPlan.topUp19Code);
      expect(result, isNotNull);
    });

    testWidgets('a plan offer buys the plan without a conversation id', (
      tester,
    ) async {
      final payments = _PaymentsStub();
      Object? result;
      await tester.pumpWidget(
        _host(
          topUps: _topUps,
          canUpgrade: true,
          payments: payments,
          onResult: (value) => result = value,
        ),
      );
      await _open(tester);

      await tester.tap(find.byKey(const ValueKey('buy-yakku_lite')));
      await tester.pumpAndSettle();

      expect(payments.lastRequest?.planCode, YakkuPlan.liteCode);
      expect(payments.lastRequest?.conversationId, isNull);
      expect(result, isNotNull);
    });
  });
}
