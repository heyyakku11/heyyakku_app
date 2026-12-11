abstract final class ApiRoutes {
  // Auth
  static const String sendOtp = '/api/v1/auth/send';
  static const String verifyOtp = '/api/v1/auth/verify';
  static const String refresh = '/api/v1/auth/refresh';
  static const String logout = '/api/v1/auth/logout';

  /// Public launch gate: `?platform=android|ios&version=1.2.3`.
  static const String appVersion = '/api/v1/app/version';

  // Devices
  static const String currentDevice = '/api/v1/devices/me';

  /// Public catalog of subscription plans (ordered by hierarchy).
  static const String plans = '/api/v1/plans';

  // Payments (Razorpay one-time checkout; JWT + live session required)
  static const String paymentOrders = '/api/v1/payments/orders';
  static const String paymentVerify = '/api/v1/payments/verify';
  static const String paymentHistory = '/api/v1/payments/history';
  // Checks
  static const String checks = '/api/v1/checks';
  static const String makeCheck = '/api/v1/checks/make';
  static const String myChecks = '/api/v1/checks/mine';

  /// Full made-check detail (options + tallies). The mine list is summary-only.
  static String myCheck(String id) => '/api/v1/checks/mine/$id';

  /// Changes the owner's own answer; only while the check is not shared yet.
  static String myCheckAnswer(String id) => '/api/v1/checks/mine/$id/answer';

  // Just-for-fun cards (no live or expiry date; made the same way as checks)
  static const String funCardTypes = '/api/v1/fun-cards/types';
  static const String savedCards = '/api/v1/saved-cards';
  static String savedCard(String cardType, String id) =>
      '/api/v1/saved-cards/$cardType/$id';
  static String funCardsOfType(String typeId) =>
      '/api/v1/fun-cards/types/$typeId/cards';
  static const String makeFunCard = '/api/v1/fun-cards/make';
  static const String myFunCards = '/api/v1/fun-cards/mine';
  static String closeMyCheck(String id) => '/api/v1/checks/mine/$id/close';
  static String reshareMyCheck(String id) => '/api/v1/checks/mine/$id/reshare';
  static String deleteMyCheck(String id) => '/api/v1/checks/mine/$id';
  static String checkOptionReasons(String checkId, String optionId) =>
      '/api/v1/checks/mine/$checkId/options/$optionId/reasons';
  static String checkCustomAnswers(String checkId) =>
      '/api/v1/checks/mine/$checkId/custom-answers';
  static String pollCustomAnswers(String pollId) =>
      '/api/v1/polls/$pollId/custom-answers';
  static String reportCheckReason(String checkId, String reasonId) =>
      '/api/v1/checks/mine/$checkId/reasons/$reasonId/report';

  // Polls (owner)
  static const String createPoll = '/api/v1/polls';

  /// Sets or changes the owner's own answer; only while the poll is a draft.
  static String pollMyAnswer(String pollId) =>
      '/api/v1/polls/$pollId/my-answer';
  static const String askedPolls = '/api/v1/polls/asked';
  static const String answeredPolls = '/api/v1/polls/answered';

  static String pollById(String pollId) => '/api/v1/polls/$pollId';

  static String closePoll(String pollId) => '/api/v1/polls/$pollId/close';
  static String resharePoll(String pollId) => '/api/v1/polls/$pollId/reshare';

  static String pollOptionReasons(String pollId, String optionId) =>
      '/api/v1/polls/$pollId/options/$optionId/reasons';
  static String reportPollReason(String pollId, String reasonId) =>
      '/api/v1/polls/$pollId/reasons/$reasonId/report';
  static String deletePoll(String pollId) => '/api/v1/polls/$pollId';

  // Shared content (polls and checks, resolved by share code)
  static String sharedContent(String shareCode) => '/api/v1/shares/$shareCode';

  /// Owner share tracking: `POST { shareCode, shareRoute }` (Instagram=0 … Facebook=3).
  static const String trackCardShare = '/api/v1/card-shares/track';

  /// App user voting (Bearer JWT). Web guests use POST /api/v1/guest/votes instead.
  static const String castVote = '/api/v1/votes';

  // User
  static const String getMe = '/api/v1/users';
  static const String deleteMe = '/api/v1/users/me';
  static const String personalityTraits = '/api/v1/personality/traits';
  static const String myPersonalityCard = '/api/v1/personality-cards/me';
  static String personalityResults(String shareCode) =>
      '/api/v1/personality-cards/$shareCode/results';

  /// A friend's card as a voter sees it (`GET`).
  static String sharedPersonalityCard(String shareCode) =>
      '/api/v1/personality-cards/$shareCode';

  /// Votes on a friend's card (`POST`).
  static String personalityVote(String shareCode) =>
      '/api/v1/personality-cards/$shareCode/votes';
  static const String personalitySelfAssessment =
      '/api/v1/personality-cards/me/self-assessment';
  static const String personalityCommunitySharing =
      '/api/v1/personality-cards/me/community-sharing';

  /// `GET` / `PATCH`: allowAskBack, pushNotification, sms, whatsApp.
  static const String userPermissions = '/api/v1/users/permissions';

  /// Asks to be notified when the community goes live.
  static const String communityNotifyMe = '/api/v1/community/notify-me';

  /// Queued community questions (before Community opens).
  static const String communityQueuedQuestions =
      '/api/v1/community/queued-questions';
  static String communityQueuedQuestion(String id) =>
      '$communityQueuedQuestions/$id';
  static const String anonymousName = '/api/v1/users/me/anonymous-name';

  // Notifications
  static const String notifications = '/api/v1/notifications';

  static const String notificationsUnreadCount = '$notifications/unread-count';
  static const String notificationsReadAll = '$notifications/read-all';
  static String notificationRead(String id) => '$notifications/$id/read';

  /// Marks the user's notifications about one card read (`contentType` is poll|check).
  static String notificationsContentRead(
    String contentType,
    String contentId,
  ) => '$notifications/content/$contentType/$contentId/read';

  // Ask back
  static const String askBackConversations = '/api/v1/ask-back/conversations';
  static String askBackConversation(String id) => '$askBackConversations/$id';
  static String askBackMessages(String id) =>
      '$askBackConversations/$id/messages';
  static String askBackRead(String id) => '$askBackConversations/$id/read';
  static String askBackReopen(String id) => '$askBackConversations/$id/reopen';
  static String askBackReport(String id) => '$askBackConversations/$id/report';
  static String askBackBlock(String id) => '$askBackConversations/$id/block';

  /// `GET ?voteId=`: what the owner can do with Ask Back on the card of a vote.
  static const String askBackAccess = '/api/v1/ask-back/access';

  /// `GET ?contentType=poll|check&contentId=`: the same, named by the card.
  static const String askBackCardAccess = '/api/v1/ask-back/card-access';

  /// `POST {voteId}`: unlocks the card with a plan ticket.
  static const String askBackUnlocks = '/api/v1/ask-back/unlocks';

  /// `GET`: people the caller blocked. `DELETE /{blockId}`: lift one block.
  static const String askBackBlocks = '/api/v1/ask-back/blocks';
  static String askBackBlockById(String blockId) => '$askBackBlocks/$blockId';

  /// SignalR hub for Ask Back real-time events (path only; see [ApiConstants.backendBaseUrl]).
  static const String askBackHub = '/hubs/ask-back';
}
