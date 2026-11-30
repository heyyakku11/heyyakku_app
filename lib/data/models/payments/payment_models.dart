import 'package:uuid/uuid.dart';

/// Creates a client idempotency key accepted by the backend
/// (`^[A-Za-z0-9._\-:/]+$`, max 128).
String newPaymentIdempotencyKey() => const Uuid().v4();

/// Internal payment order lifecycle (`PaymentOrderStatus` enum names).
abstract final class PaymentOrderStatuses {
  static const created = 'Created';
  static const pending = 'Pending';
  static const paid = 'Paid';
  static const failed = 'Failed';
  static const cancelled = 'Cancelled';
  static const expired = 'Expired';

  static bool isTerminal(String status) => switch (status) {
        paid || failed || cancelled || expired => true,
        _ => false,
      };

  static bool isOpen(String status) =>
      status == created || status == pending;

  static bool isFulfilled(String status) => status == paid;
}

/// What was purchased (`PaymentPurchaseType` enum names).
abstract final class PaymentPurchaseTypes {
  static const userPlan = 'UserPlan';
  static const cardUnlock = 'CardUnlock';

  /// Extra messages for one conversation; the user's plan does not change.
  static const conversationTopUp = 'ConversationTopUp';
}

/// `POST /api/v1/payments/orders` body. Never includes amount — backend prices.
class CreatePaymentOrderRequest {
  const CreatePaymentOrderRequest({
    required this.planCode,
    required this.idempotencyKey,
    this.contentType,
    this.contentId,
    this.conversationId,
  });

  final String planCode;
  final String idempotencyKey;

  /// `poll` or `check` when buying permanent access to one card (`this_card`).
  final String? contentType;
  final String? contentId;

  /// The asker's chat, required for conversation top-ups (`top_up_19`/`top_up_29`).
  final String? conversationId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'planCode': planCode,
      'idempotencyKey': idempotencyKey,
      if (contentType != null) 'contentType': contentType,
      if (contentId != null) 'contentId': contentId,
      if (conversationId != null) 'conversationId': conversationId,
    };
  }
}

/// Checkout payload from `POST /api/v1/payments/orders`.
///
/// Contains the public Razorpay Key ID only — never a secret.
class CreatePaymentOrderResponse {
  const CreatePaymentOrderResponse({
    required this.orderId,
    required this.razorpayOrderId,
    required this.razorpayKeyId,
    required this.amountInPaise,
    required this.currency,
    required this.purchaseType,
    required this.planCode,
    required this.planName,
    required this.status,
    required this.expiresAt,
    this.contentType,
    this.contentId,
    this.conversationId,
  });

  final String orderId;
  final String razorpayOrderId;
  final String razorpayKeyId;
  final int amountInPaise;
  final String currency;
  final String purchaseType;
  final String planCode;
  final String planName;
  final String status;
  final DateTime expiresAt;
  final String? contentType;
  final String? contentId;
  final String? conversationId;

  bool get isCardUnlock => purchaseType == PaymentPurchaseTypes.cardUnlock;

  bool get isConversationTopUp =>
      purchaseType == PaymentPurchaseTypes.conversationTopUp;

  factory CreatePaymentOrderResponse.fromJson(Map<String, dynamic> json) {
    return CreatePaymentOrderResponse(
      orderId: json['orderId']?.toString() ?? '',
      razorpayOrderId: json['razorpayOrderId'] as String? ?? '',
      razorpayKeyId: json['razorpayKeyId'] as String? ?? '',
      amountInPaise: (json['amountInPaise'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      purchaseType: json['purchaseType'] as String? ?? '',
      planCode: json['planCode'] as String? ?? '',
      planName: json['planName'] as String? ?? '',
      status: json['status'] as String? ?? '',
      expiresAt: _parseDateRequired(json['expiresAt']),
      contentType: json['contentType'] as String?,
      contentId: json['contentId']?.toString(),
      conversationId: json['conversationId']?.toString(),
    );
  }
}

/// `POST /api/v1/payments/verify` body from the Razorpay Checkout callback.
class VerifyPaymentRequest {
  const VerifyPaymentRequest({
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'razorpayOrderId': razorpayOrderId,
      'razorpayPaymentId': razorpayPaymentId,
      'razorpaySignature': razorpaySignature,
    };
  }
}

/// Result of backend signature + capture verification / fulfillment.
class VerifyPaymentResponse {
  const VerifyPaymentResponse({
    required this.orderId,
    required this.status,
    required this.alreadyFulfilled,
    required this.purchaseType,
    this.planCode,
    this.planExpiresAt,
    this.contentType,
    this.contentId,
    this.razorpayPaymentId,
    this.conversationId,
    this.topUpCredits,
  });

  final String orderId;
  final String status;
  final bool alreadyFulfilled;
  final String purchaseType;
  final String? planCode;
  final DateTime? planExpiresAt;
  final String? contentType;
  final String? contentId;
  final String? razorpayPaymentId;

  /// Conversation top-up only: the chat that received the messages.
  final String? conversationId;

  /// Conversation top-up only: messages granted by this payment.
  final int? topUpCredits;

  bool get isPaid => PaymentOrderStatuses.isFulfilled(status);

  factory VerifyPaymentResponse.fromJson(Map<String, dynamic> json) {
    return VerifyPaymentResponse(
      orderId: json['orderId']?.toString() ?? '',
      status: json['status'] as String? ?? '',
      alreadyFulfilled: json['alreadyFulfilled'] as bool? ?? false,
      purchaseType: json['purchaseType'] as String? ?? '',
      planCode: json['planCode'] as String?,
      planExpiresAt: _parseDate(json['planExpiresAt']),
      contentType: json['contentType'] as String?,
      contentId: json['contentId']?.toString(),
      razorpayPaymentId: json['razorpayPaymentId'] as String?,
      conversationId: json['conversationId']?.toString(),
      topUpCredits: (json['topUpCredits'] as num?)?.toInt(),
    );
  }
}

/// One row from `GET /api/v1/payments/history`.
class PaymentHistoryItem {
  const PaymentHistoryItem({
    required this.orderId,
    required this.status,
    required this.planName,
    required this.amountInPaise,
    required this.currency,
    required this.createdAt,
    this.razorpayOrderId,
    this.contentType,
    this.contentId,
  });

  final String orderId;
  final String status;
  final String planName;
  final int amountInPaise;
  final String currency;
  final String? razorpayOrderId;

  /// `poll` or `check` for a permanent card unlock; null for a plan purchase.
  final String? contentType;
  final String? contentId;
  final DateTime createdAt;

  /// True when the order bought permanent access to one card.
  bool get isCardUnlock =>
      (contentType?.isNotEmpty ?? false) && (contentId?.isNotEmpty ?? false);

  /// [PaymentPurchaseTypes] value worked out from the card fields.
  String get purchaseType =>
      isCardUnlock ? PaymentPurchaseTypes.cardUnlock : PaymentPurchaseTypes.userPlan;

  bool get isPaid => PaymentOrderStatuses.isFulfilled(status);
  bool get isOpen => PaymentOrderStatuses.isOpen(status);
  bool get isTerminal => PaymentOrderStatuses.isTerminal(status);

  String get formattedAmount {
    final major = (amountInPaise / 100).round();
    if (currency.toUpperCase() == 'INR' || currency.isEmpty) {
      return '₹$major';
    }
    return '$currency $major';
  }

  factory PaymentHistoryItem.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryItem(
      orderId: json['orderId']?.toString() ?? '',
      status: json['status'] as String? ?? '',
      planName: json['planName'] as String? ?? '',
      amountInPaise: (json['amountInPaise'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      razorpayOrderId: json['razorpayOrderId'] as String?,
      contentType: json['contentType'] as String?,
      contentId: json['contentId']?.toString(),
      createdAt: _parseDateRequired(json['createdAt']),
    );
  }
}
/// Paginated history page (`page` / `pageSize` meta from the API).
class PaymentHistoryPage {
  const PaymentHistoryPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  final List<PaymentHistoryItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  bool get hasMore => page < totalPages;

  factory PaymentHistoryPage.fromApi({
    required List<PaymentHistoryItem> items,
    required dynamic meta,
  }) {
    var page = 1;
    var pageSize = items.length;
    var totalCount = items.length;
    var totalPages = 1;
    if (meta is Map) {
      final map = Map<String, dynamic>.from(meta);
      page = (map['page'] as num?)?.toInt() ?? page;
      pageSize = (map['pageSize'] as num?)?.toInt() ?? pageSize;
      totalCount = (map['totalCount'] as num?)?.toInt() ?? totalCount;
      totalPages = (map['totalPages'] as num?)?.toInt() ?? totalPages;
    }
    return PaymentHistoryPage(
      items: items,
      page: page,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

DateTime _parseDateRequired(Object? value) {
  return _parseDate(value) ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}
