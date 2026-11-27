abstract final class StorageKeys {
  // Secure storage
  static const accessToken = 'accessToken';
  static const refreshToken = 'refreshToken';

  /// Last payment order awaiting backend verification / status recovery.
  static const pendingPaymentOrder = 'pendingPaymentOrder';

  // Preferences
  static const isUserLogged = 'isUserLogged';

  /// Set once the user finishes or skips onboarding. Stays true across logout.
  static const hasCompletedOnboarding = 'hasCompletedOnboarding';

  /// The avatar background colour chosen on the edit-profile screen.
  static const avatarColor = 'avatarColor';

  static const displayName = 'displayName';

  /// Plan code from the last successful verify-OTP (`free`, `yakku_lite`, …).
  static const currentPlanCode = 'currentPlanCode';

  /// JSON list of the plans catalog from `GET /api/v1/plans` (same for everyone).
  static const plansCatalog = 'plansCatalog';

  /// JSON of the signed-in user's current plan (`account.currentPlan`).
  static const currentPlanDetails = 'currentPlanDetails';

  /// The You tab header from the last profile load: name and cards made.
  static const profileName = 'profileName';
  static const profileCardsMade = 'profileCardsMade';
  static const profileVotesCast = 'profileVotesCast';

  static const installationId = 'installationId';

  static const isNotificationAllowed = 'isNotificationAllowed';
  static const notificationPermissionAsked = 'notificationPermissionAsked';

  // You tab privacy settings kept on device (not sent to the server).
  static const privacyTellVoters = 'privacyTellVoters';
  static const privacyKindMode = 'privacyKindMode';

  /// Account setting "Let people I answer ask me back", copied from the server.
  /// Absent until first loaded; deleted on logout.
  static const settingsAllowAskBack = 'settingsAllowAskBack';

  /// Account permissions "SMS" and "WhatsApp", copied from the server.
  /// Absent until first loaded; deleted on logout.
  static const settingsSms = 'settingsSms';
  static const settingsWhatsApp = 'settingsWhatsApp';

  /// This device's push switch (server `isPushAllowed`), copied from the server.
  /// Absent until first loaded; deleted on logout.
  static const settingsPushAllowed = 'settingsPushAllowed';

  /// "Notify me when it opens" on the Community placeholder (device only).
  static const communityNotifyMe = 'communityNotifyMe';

  /// Plan the user meant to buy before being sent to sign-up.
  static const pendingPurchaseIntent = 'pendingPurchaseIntent';

  /// Content ids whose ready-celebration (confetti) the user has already watched.
  static const seenCardResultsCelebrations = 'seenCardResultsCelebrations';

  /// User dismissed the Instagram Story link-sticker tip ("Don't show again").
  static const hideInstagramStoryTip = 'hideInstagramStoryTip';
}
