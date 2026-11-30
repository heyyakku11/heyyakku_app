import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/payments/payment_error_codes.dart';
import 'package:yakku/data/models/ask_back/ask_back_models.dart';
import 'package:yakku/data/models/payments/payment_models.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';

YakkuPlan topUp({required String code, required int price, required int n}) {
  return YakkuPlan(
    code: code,
    name: code == YakkuPlan.topUp19Code ? 'Top up 19' : 'Top up 29',
    priceMinor: price,
    currency: 'INR',
    askBackMessageLimit: n,
  );
}

void main() {
  final top19 = topUp(code: YakkuPlan.topUp19Code, price: 1900, n: 3);
  final top29 = topUp(code: YakkuPlan.topUp29Code, price: 2900, n: 5);

  group('conversation top-up plans', () {
    test('are recognised as top-ups and nothing else', () {
      expect(top19.isConversationTopUp, isTrue);
      expect(top29.isConversationTopUp, isTrue);
      expect(YakkuPlan.isConversationTopUpCode('yakku_lite'), isFalse);
      expect(YakkuPlan.isConversationTopUpCode('this_card'), isFalse);
    });

    test('show message count and price in copy', () {
      expect(top19.detailLine, '3 more messages');
      expect(top19.formattedPrice, '₹19');
      expect(top19.purchaseButtonLabel, 'Add 3 messages · ₹19');
      expect(top29.purchaseButtonLabel, 'Add 5 messages · ₹29');
    });

    test('are purchasable only as conversation top-ups, not in the plans sheet',
        () {
      final catalog = [top19, top29];
      expect(
        planPurchaseAvailability(
          plan: top19,
          effectiveCode: YakkuPlan.freeCode,
        ),
        PlanPurchaseAvailability.available,
      );
      expect(
        purchasablePlansForSheet(catalog: catalog, includeThisCard: true),
        isEmpty,
      );
      expect(
        plansAboveCurrent(
          catalog: catalog,
          effectiveCode: YakkuPlan.freeCode,
        ),
        isEmpty,
      );
    });

    test('a zero-priced top-up is not offered', () {
      final free = topUp(code: YakkuPlan.topUp19Code, price: 0, n: 3);
      expect(
        planPurchaseAvailability(plan: free, effectiveCode: YakkuPlan.freeCode),
        PlanPurchaseAvailability.unavailable,
      );
    });
  });

  group('CreatePaymentOrderRequest', () {
    test('sends conversationId for a top-up and no card context', () {
      const request = CreatePaymentOrderRequest(
        planCode: YakkuPlan.topUp19Code,
        idempotencyKey: 'key-1',
        conversationId: 'c-1',
      );
      expect(request.toJson(), {
        'planCode': 'top_up_19',
        'idempotencyKey': 'key-1',
        'conversationId': 'c-1',
      });
    });

    test('omits conversationId for ordinary plans', () {
      const request = CreatePaymentOrderRequest(
        planCode: YakkuPlan.liteCode,
        idempotencyKey: 'key-2',
      );
      expect(request.toJson().containsKey('conversationId'), isFalse);
    });
  });

  group('CreatePaymentOrderResponse', () {
    test('reads a conversation top-up order', () {
      final response = CreatePaymentOrderResponse.fromJson({
        'orderId': 'o-1',
        'razorpayOrderId': 'rzp_1',
        'razorpayKeyId': 'rzp_test_key',
        'amountInPaise': 1900,
        'currency': 'INR',
        'purchaseType': 'ConversationTopUp',
        'planCode': 'top_up_19',
        'planName': 'Top up 19',
        'status': 'Created',
        'expiresAt': '2026-12-01T00:00:00Z',
        'conversationId': 'c-9',
      });
      expect(response.isConversationTopUp, isTrue);
      expect(response.isCardUnlock, isFalse);
      expect(response.conversationId, 'c-9');
    });
  });

  group('VerifyPaymentResponse', () {
    test('reads conversation top-up credits', () {
      final verify = VerifyPaymentResponse.fromJson({
        'orderId': 'o-1',
        'status': 'Fulfilled',
        'alreadyFulfilled': false,
        'purchaseType': 'ConversationTopUp',
        'conversationId': 'c-9',
        'topUpCredits': 3,
      });
      expect(verify.conversationId, 'c-9');
      expect(verify.topUpCredits, 3);
    });
  });

  group('ask back conversation top-up fields', () {
    Map<String, dynamic> conversationJson({
      bool canTopUp = false,
      bool canUpgrade = false,
      List<Map<String, dynamic>> topUps = const [],
    }) {
      return {
        'id': 'c-1',
        'status': 'active',
        'myRole': 'asker',
        'other': {'anonymousName': 'Blue fox'},
        'context': {'contentType': 'poll'},
        'createdAt': '2026-11-01T10:00:00Z',
        'unreadCount': 0,
        'canSend': false,
        'canReopen': false,
        'canUnblock': false,
        'turn': 'done',
        'messagesLeft': 0,
        'canTopUp': canTopUp,
        'canUpgrade': canUpgrade,
        'topUpPlans': topUps,
      };
    }

    test('parses the top-up packs and flags', () {
      final conversation = AskBackConversation.fromJson(
        conversationJson(
          canTopUp: true,
          canUpgrade: true,
          topUps: [
            {
              'planCode': 'top_up_19',
              'planName': 'Top up 19',
              'priceMinor': 1900,
              'currency': 'INR',
              'messageCount': 3,
            },
            {
              'planCode': 'top_up_29',
              'planName': 'Top up 29',
              'priceMinor': 2900,
              'currency': 'INR',
              'messageCount': 5,
            },
          ],
        ),
      );
      expect(conversation.canTopUp, isTrue);
      expect(conversation.canUpgrade, isTrue);
      expect(conversation.topUpPlans.map((o) => o.messageCount), [3, 5]);
      final plan = conversation.topUpPlans.first.toPlan();
      expect(plan.isConversationTopUp, isTrue);
      expect(plan.purchaseButtonLabel, 'Add 3 messages · ₹19');
    });

    test('defaults to no top-up when the server omits the fields', () {
      final json = conversationJson()
        ..remove('canTopUp')
        ..remove('canUpgrade')
        ..remove('topUpPlans');
      final conversation = AskBackConversation.fromJson(json);
      expect(conversation.canTopUp, isFalse);
      expect(conversation.canUpgrade, isFalse);
      expect(conversation.topUpPlans, isEmpty);
    });

    test('copyWith keeps the top-up data unless it is changed', () {
      final conversation = AskBackConversation.fromJson(
        conversationJson(canTopUp: true, canUpgrade: true),
      );
      final copy = conversation.copyWith(canSend: true);
      expect(copy.canTopUp, isTrue);
      expect(copy.canUpgrade, isTrue);
      expect(copy.copyWith(canTopUp: false).canTopUp, isFalse);
    });

    test('list items carry the flags from the list response', () {
      final item = AskBackListItem.fromJson({
        'id': 'c-1',
        'status': 'active',
        'myRole': 'asker',
        'other': {'anonymousName': 'Blue fox'},
        'context': {'contentType': 'poll'},
        'lastMessage': null,
        'lastActivityAt': '2026-11-01T10:00:00Z',
        'unreadCount': 0,
        'turn': 'done',
        'canTopUp': true,
        'canUpgrade': false,
      });
      expect(item.canTopUp, isTrue);
      expect(item.canUpgrade, isFalse);
      expect(item.copyWith(unreadCount: 2).canTopUp, isTrue);
    });
  });

  group('PaymentErrorCodes', () {
    test('maps the top-up refusal to copy and treats it as a business rule',
        () {
      expect(
        PaymentErrorCodes.askBackTopUpNotAvailable,
        'ASK_BACK_TOP_UP_NOT_AVAILABLE',
      );
      expect(
        PaymentErrorCodes.userMessage(
          PaymentErrorCodes.askBackTopUpNotAvailable,
        ),
        isNotNull,
      );
      expect(
        PaymentErrorCodes.isPurchaseRejected(
          PaymentErrorCodes.askBackTopUpNotAvailable,
        ),
        isTrue,
      );
    });
  });
}
