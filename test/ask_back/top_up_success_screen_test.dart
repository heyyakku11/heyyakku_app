import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/payments/payment_confirm_result.dart';
import 'package:yakku/presentation/payments/payment_flow_surfaces.dart';
import 'package:yakku/presentation/screens/ask_back/top_up_success_screen.dart';

Widget _host(Future<void> Function(BuildContext) onOpen) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => onOpen(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows what was added and the asks left, for +3 and +5', (
    tester,
  ) async {
    for (final asks in [3, 5]) {
      await tester.pumpWidget(MaterialApp(home: TopUpSuccessScreen(asks: asks)));

      expect(find.text('$asks asks added'), findsOneWidget);
      expect(
        find.text('Keep asking. You have $asks left in this chat.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('top-up-success-check')), findsOneWidget);
      expect(find.text('Back to the chat'), findsOneWidget);
    }
  });

  testWidgets('a single ask is worded in the singular', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TopUpSuccessScreen(asks: 1)));
    expect(find.text('1 ask added'), findsOneWidget);
  });

  testWidgets('Back to the chat closes the screen', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      _host((context) async {
        await showTopUpSuccess(context, asks: 3);
        closed = true;
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('3 asks added'), findsOneWidget);
    expect(closed, isFalse);

    await tester.tap(find.byKey(const ValueKey('top-up-success-back')));
    await tester.pumpAndSettle();
    expect(find.text('3 asks added'), findsNothing);
    expect(closed, isTrue);
  });

  testWidgets('a silent success shows no generic payment dialog', (
    tester,
  ) async {
    bool? retry;
    await tester.pumpWidget(
      _host((context) async {
        retry = await presentPaymentConfirmOutcome(
          context,
          const PaymentConfirmFulfilled(
            orderId: 'o-1',
            purchaseType: 'ConversationTopUp',
          ),
          success: const PaymentSuccessCopy.silent(),
        );
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(retry, isFalse);
    expect(find.text('Payment successful'), findsNothing);
  });

  testWidgets('without silent the generic success dialog still shows', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host((context) async {
        await presentPaymentConfirmOutcome(
          context,
          const PaymentConfirmFulfilled(
            orderId: 'o-1',
            purchaseType: 'ConversationTopUp',
          ),
        );
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Payment successful'), findsOneWidget);
  });
}
