import 'package:flutter/material.dart';
import 'package:yakku/core/auth/auth_controller.dart';
import 'package:yakku/core/auth/login_auth_service.dart';
import 'package:yakku/core/background/background_api_worker.dart';
import 'package:yakku/core/device/device_registration_service.dart';
import 'package:yakku/core/payments/payment_flow_controller.dart';
import 'package:yakku/core/payments/pending_payment_store.dart';
import 'package:yakku/core/payments/pending_purchase_intent.dart';
import 'package:yakku/core/payments/razorpay_checkout_service.dart';
import 'package:yakku/core/realtime/ask_back_realtime_service.dart';
import 'package:yakku/core/storage/results_cache.dart';
import 'package:yakku/data/datasources/ask_back_remote_data_source.dart';
import 'package:yakku/data/datasources/payment_remote_data_source.dart';
import 'package:yakku/presentation/screens/ask_back/ask_back_inbox_controller.dart';
import 'package:yakku/core/theme/theme_controller.dart';
import 'package:yakku/data/datasources/notification_remote_data_source.dart';
import 'package:yakku/data/datasources/user_remote_data_source.dart';
import 'package:yakku/data/repositories/activity_poll_repository.dart';
import 'package:yakku/data/repositories/card_share_api_repository.dart';
import 'package:yakku/data/repositories/check_api_repository.dart';
import 'package:yakku/data/repositories/draft_poll_store.dart';
import 'package:yakku/data/repositories/mock_poll_repository.dart';
import 'package:yakku/data/repositories/activity_repository.dart';
import 'package:yakku/data/repositories/home_repository.dart';
import 'package:yakku/data/repositories/my_cards_repository.dart';
import 'package:yakku/data/repositories/personality_card_store.dart';
import 'package:yakku/data/repositories/plans_store.dart';
import 'package:yakku/data/repositories/profile_store.dart';
import 'package:yakku/data/repositories/poll_api_repository.dart';
import 'package:yakku/domain/repositories/poll_repository.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.themeController,
    required this.authController,
    required this.loginAuth,
    required this.backgroundApiWorker,
    required this.polls,
    required this.pollApi,
    required this.checkApi,
    required this.cardShareApi,
    required this.activityPolls,
    required this.myCards,
    required this.home,
    required this.activity,
    required this.userRemote,
    required this.payments,
    required this.pendingPayments,
    required this.pendingPurchase,
    required this.paymentFlow,
    required this.razorpayCheckout,
    required this.notifications,
    required this.deviceRegistration,
    required this.draftPolls,
    required this.askBack,
    required this.askBackRealtime,
    required this.askBackInbox,
    required this.personalityCards,
    required this.plans,
    required this.profile,
    this.resultsCache,
    required super.child,
  });

  final ThemeController themeController;
  final AuthController authController;
  final LoginAuthService loginAuth;
  final BackgroundApiWorker backgroundApiWorker;
  final MockPollRepository polls;
  final PollApiRepository pollApi;
  final CheckApiRepository checkApi;

  /// Owner share-destination counters (`POST /api/v1/card-shares/track`).
  final CardShareApiRepository cardShareApi;
  final ActivityPollRepository activityPolls;

  /// The My cards list: kept on the device, refreshed from the API, delete-safe offline.
  final MyCardsRepository myCards;

  /// The Home feed (live checks, fun cards): kept on the device, refreshed from the API, usable offline.
  final HomeRepository home;

  /// The Activity notifications: kept on the device, refreshed from the API, read marks synced in the background.
  final ActivityRepository activity;
  final UserRemoteDataSource userRemote;
  final PaymentRemoteDataSource payments;
  final PendingPaymentStore pendingPayments;
  final PendingPurchaseStore pendingPurchase;
  final PaymentFlowController paymentFlow;
  final RazorpayCheckoutService razorpayCheckout;
  final NotificationRemoteDataSource notifications;
  final DeviceRegistrationService deviceRegistration;
  final DraftPollStore draftPolls;
  final AskBackRemoteDataSource askBack;
  final AskBackRealtime askBackRealtime;
  final AskBackInboxController askBackInbox;

  /// The user's personality card, shared by every screen that shows it.
  final PersonalityCardStore personalityCards;

  /// The plans catalog and the user's current plan, saved on the device and
  /// refreshed from the API.
  final PlansStore plans;

  /// The You tab header (name, cards made), saved on the device.
  final ProfileStore profile;

  /// Last responses behind the results and option detail screens. Null in
  /// widget tests that do not need it.
  final ResultsCache? resultsCache;

  PollRepository get repository => polls;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return themeController != oldWidget.themeController ||
        authController != oldWidget.authController ||
        loginAuth != oldWidget.loginAuth ||
        backgroundApiWorker != oldWidget.backgroundApiWorker ||
        polls != oldWidget.polls ||
        pollApi != oldWidget.pollApi ||
        checkApi != oldWidget.checkApi ||
        cardShareApi != oldWidget.cardShareApi ||
        activityPolls != oldWidget.activityPolls ||
        myCards != oldWidget.myCards ||
        home != oldWidget.home ||
        activity != oldWidget.activity ||
        userRemote != oldWidget.userRemote ||
        payments != oldWidget.payments ||
        pendingPayments != oldWidget.pendingPayments ||
        pendingPurchase != oldWidget.pendingPurchase ||
        paymentFlow != oldWidget.paymentFlow ||
        razorpayCheckout != oldWidget.razorpayCheckout ||
        notifications != oldWidget.notifications ||
        deviceRegistration != oldWidget.deviceRegistration ||
        draftPolls != oldWidget.draftPolls ||
        askBack != oldWidget.askBack ||
        askBackRealtime != oldWidget.askBackRealtime ||
        askBackInbox != oldWidget.askBackInbox ||
        personalityCards != oldWidget.personalityCards ||
        plans != oldWidget.plans ||
        profile != oldWidget.profile ||
        resultsCache != oldWidget.resultsCache;
  }
}
