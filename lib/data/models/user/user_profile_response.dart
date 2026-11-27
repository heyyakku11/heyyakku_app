class UserPlanResponse {
  final String id;
  final String code;
  final String name;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final bool isExpired;

  /// Cards unlockable on this activation; null means unlimited (Love).
  final int? unlockTickets;

  /// Plan-sourced unlocks used on the current entitlement.
  final int cardsUnlocked;

  const UserPlanResponse({
    required this.id,
    required this.code,
    required this.name,
    this.activatedAt,
    this.expiresAt,
    this.isExpired = false,
    this.unlockTickets,
    this.cardsUnlocked = 0,
  });

  factory UserPlanResponse.fromJson(Map<String, dynamic> json) {
    return UserPlanResponse(
      id: json['id']?.toString() ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      activatedAt: _parseDate(json['activatedAt']),
      expiresAt: _parseDate(json['expiresAt']),
      isExpired: json['isExpired'] as bool? ?? false,
      unlockTickets: (json['unlockTickets'] as num?)?.toInt(),
      cardsUnlocked: (json['cardsUnlocked'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'activatedAt': activatedAt?.toUtc().toIso8601String(),
        'expiresAt': expiresAt?.toUtc().toIso8601String(),
        'isExpired': isExpired,
        'unlockTickets': unlockTickets,
        'cardsUnlocked': cardsUnlocked,
      };

  /// This plan with [isExpired] set once [expiresAt] has passed. A saved copy
  /// can outlive the moment the plan ended, so it is checked when read.
  UserPlanResponse withLocalExpiry() {
    final end = expiresAt;
    if (isExpired || end == null || end.isAfter(DateTime.now())) return this;
    return UserPlanResponse(
      id: id,
      code: code,
      name: name,
      activatedAt: activatedAt,
      expiresAt: expiresAt,
      isExpired: true,
      unlockTickets: unlockTickets,
      cardsUnlocked: cardsUnlocked,
    );
  }

  /// Whole days remaining until [expiresAt]; null when there is no expiry.
  int? get daysLeft {
    final end = expiresAt?.toUtc();
    if (end == null) return null;
    final now = DateTime.now().toUtc();
    if (!end.isAfter(now)) return 0;
    final seconds = end.difference(now).inSeconds;
    return (seconds / Duration.secondsPerDay).ceil();
  }
}

/// `data` of `GET /api/v1/users`, grouped by what the fields describe:
/// `profile` (how the user appears), `account` (the current plan), `stats`
/// (counts and streak) and `settings`.
class UserProfileResponse {
  final UserProfileDetails profile;
  final UserAccountDetails account;
  final UserStatsDetails stats;
  final UserSettings settings;

  const UserProfileResponse({
    required this.profile,
    required this.account,
    required this.stats,
    this.settings = const UserSettings(),
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    return UserProfileResponse(
      profile: UserProfileDetails.fromJson(_asMap(json['profile'])),
      account: UserAccountDetails.fromJson(_asMap(json['account'])),
      stats: UserStatsDetails.fromJson(_asMap(json['stats'])),
      settings: UserSettings.fromJson(_asMap(json['settings'])),
    );
  }
}

/// The `settings` block of `GET /api/v1/users`. The full set of account
/// permissions is `GET/PATCH /api/v1/users/permissions` ([UserPermissions]).
class UserSettings {
  /// Whether people the user answers may ask them back.
  final bool allowAskBack;

  const UserSettings({this.allowAskBack = true});

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(allowAskBack: json['allowAskBack'] as bool? ?? true);
  }
}

/// What the signed-in user allows: `GET/PATCH /api/v1/users/permissions`.
/// Push notifications here are the account choice; the per-device switch is
/// `/api/v1/devices/me`.
class UserPermissions {
  /// People the user answers may ask them back. On by default.
  final bool allowAskBack;

  /// Off by default.
  final bool pushNotification;

  /// On by default.
  final bool sms;

  /// On by default.
  final bool whatsApp;

  const UserPermissions({
    this.allowAskBack = true,
    this.pushNotification = false,
    this.sms = true,
    this.whatsApp = true,
  });

  factory UserPermissions.fromJson(Map<String, dynamic> json) {
    return UserPermissions(
      allowAskBack: json['allowAskBack'] as bool? ?? true,
      pushNotification: json['pushNotification'] as bool? ?? false,
      sms: json['sms'] as bool? ?? true,
      whatsApp: json['whatsApp'] as bool? ?? true,
    );
  }
}

class UserProfileDetails {
  final String anonymousName;

  const UserProfileDetails({required this.anonymousName});

  factory UserProfileDetails.fromJson(Map<String, dynamic> json) {
    return UserProfileDetails(
      anonymousName: json['anonymousName'] as String? ?? '',
    );
  }
}

class UserAccountDetails {
  final UserPlanResponse? currentPlan;

  const UserAccountDetails({this.currentPlan});

  factory UserAccountDetails.fromJson(Map<String, dynamic> json) {
    final plan = json['currentPlan'];
    return UserAccountDetails(
      currentPlan: plan is Map<String, dynamic>
          ? UserPlanResponse.fromJson(plan)
          : null,
    );
  }
}

class UserStatsDetails {
  /// Polls created plus checks made.
  final int cardsMade;

  /// Votes cast on other people's polls and checks.
  final int votesCast;
  final UserStreakSummary streak;

  const UserStatsDetails({
    required this.cardsMade,
    required this.votesCast,
    required this.streak,
  });

  factory UserStatsDetails.fromJson(Map<String, dynamic> json) {
    return UserStatsDetails(
      cardsMade: (json['cardsMade'] as num?)?.toInt() ?? 0,
      votesCast: (json['votesCast'] as num?)?.toInt() ?? 0,
      streak: UserStreakSummary.fromJson(_asMap(json['streak'])),
    );
  }
}

class UserStreakSummary {
  /// The running streak today; zero once a whole day has been missed.
  final int currentStreak;
  final int longestStreak;

  const UserStreakSummary({
    required this.currentStreak,
    required this.longestStreak,
  });

  factory UserStreakSummary.fromJson(Map<String, dynamic> json) {
    return UserStreakSummary(
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  return value is Map<String, dynamic> ? value : const <String, dynamic>{};
}

DateTime? _parseDate(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}
