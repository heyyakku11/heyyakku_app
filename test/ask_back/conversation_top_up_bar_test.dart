import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/presentation/screens/ask_back/ask_back_chat_widgets.dart';

YakkuPlan _topUp(String code, int price, int messages) => YakkuPlan(
  code: code,
  name: code == YakkuPlan.topUp19Code ? 'Top up 19' : 'Top up 29',
  priceMinor: price,
  currency: 'INR',
  askBackMessageLimit: messages,
);

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Align(alignment: Alignment.bottomCenter, child: child)),
  );
}

void main() {
  testWidgets('one Keep talking button opens the combined sheet', (
    tester,
  ) async {
    var keepTalking = 0;
    var unlocks = 0;
    await tester.pumpWidget(
      _host(
        FreeAskUsedBar(
          waitingReplies: 2,
          cardUnlocked: true,
          onUnlock: () => unlocks++,
          onTopUp: () => keepTalking++,
          topUpPlans: [
            _topUp(YakkuPlan.topUp29Code, 2900, 5),
            _topUp(YakkuPlan.topUp19Code, 1900, 3),
          ],
        ),
      ),
    );

    expect(find.text('Your asks are used up'), findsOneWidget);
    expect(find.text('Keep talking'), findsOneWidget);
    // Plans now live in the sheet, not in a second link on the bar.
    expect(find.byKey(const ValueKey('chat-upgrade')), findsNothing);
    expect(find.textContaining('Get Yakku Lite or Love'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('chat-top-up')));
    await tester.pump();
    expect(keepTalking, 1);
    expect(unlocks, 0);
  });

  testWidgets('without a top-up it keeps the unlock / plans call to action', (
    tester,
  ) async {
    var unlocks = 0;
    await tester.pumpWidget(
      _host(
        FreeAskUsedBar(
          waitingReplies: 1,
          onUnlock: () => unlocks++,
        ),
      ),
    );

    expect(find.text('Your free ask back is used'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-top-up')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('free-ask-unlock')));
    await tester.pump();
    expect(unlocks, 1);
  });

  testWidgets('a top-up without packs is not offered', (tester) async {
    await tester.pumpWidget(
      _host(
        FreeAskUsedBar(
          waitingReplies: 1,
          onUnlock: () {},
          onTopUp: () {},
        ),
      ),
    );

    expect(find.byKey(const ValueKey('chat-top-up')), findsNothing);
    expect(find.byKey(const ValueKey('free-ask-unlock')), findsOneWidget);
  });
}
