import 'package:yakku/core/constants/app_limits.dart';

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

class UserCheckOptionResponse {
  const UserCheckOptionResponse({
    required this.id,
    required this.text,
    this.votes,
    this.whyCount,
  });

  final String id;
  final String text;

  /// Null until the caller is allowed to see results.
  final int? votes;

  /// Voters who gave a reason; null until results are visible.
  final int? whyCount;

  factory UserCheckOptionResponse.fromJson(Map<String, dynamic> json) {
    return UserCheckOptionResponse(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      // List/detail payloads use either `votes` or poll-style `voteCount`.
      votes: _asInt(json['votes']) ?? _asInt(json['voteCount']),
      whyCount: _asInt(json['whyCount']),
    );
  }
}

/// A check the user made, from `POST /checks/make` and `GET /checks/mine`.
class UserCheckResponse {
  const UserCheckResponse({
    required this.id,
    required this.checkId,
    required this.title,
    required this.question,
    required this.backgroundColor,
    required this.shareCode,
    required this.isOwner,
    required this.options,
    this.myVoteOptionId,
    this.myCustomAnswer,
    this.totalVotes,
    this.customAnswerVotes,
    this.minVotes = AppLimits.minVotesToReveal,
    this.voteProgress = 0,
    this.resultsUnlocked = false,
    this.createdAt,
    this.expiresAt,
    this.isClosed = false,
    this.closedAt,
    this.status = '',
    this.isFunCard = false,
  });

  final String id;
  final String checkId;
  final String title;
  final String question;
  final String backgroundColor;
  final String shareCode;
  final bool isOwner;
  final String? myVoteOptionId;
  final String? myCustomAnswer;
  final int? totalVotes;
  final int? customAnswerVotes;

  /// Votes from others needed before results are revealed.
  final int minVotes;

  /// Votes from others so far (the owner's own answer isn't counted).
  final int voteProgress;
  final bool resultsUnlocked;
  final List<UserCheckOptionResponse> options;
  final DateTime? createdAt;

  /// When the card stops taking answers on its own: 24 hours after a fun card was made, and after each reshare.
  /// Null for a made weekly check, which has none.
  final DateTime? expiresAt;

  /// True when the owner closed the card or its time ran out.
  final bool isClosed;

  /// When the owner closed the card; null while it is open.
  final DateTime? closedAt;

  /// Lifecycle state from the server. Before sharing it is `CREATED` for a
  /// check and `DRAFT` for a fun card; then `ACTIVE`, `CLOSED` or `EXPIRED`.
  final String status;

  /// A made fun card rather than a weekly check. It has its own endpoints;
  /// the payload looks the same, so whoever loads it says which it is.
  final bool isFunCard;

  /// The name the API uses for this card (access, payments, notifications).
  String get contentType => isFunCard ? 'funcard' : 'check';

  /// The owner may change their own answer only before the card is shared.
  bool get canEditAnswer =>
      isOwner &&
      !isClosed &&
      const {'CREATED', 'DRAFT'}.contains(status.toUpperCase());

  /// True when the server has actually sent the results.
  bool get resultsVisible => resultsUnlocked && totalVotes != null;

  factory UserCheckResponse.fromJson(
    Map<String, dynamic> json, {
    bool isFunCard = false,
  }) {
    final rawOptions =
        json['options'] as List<dynamic>? ??
        json['pollOptions'] as List<dynamic>? ??
        const [];
    return UserCheckResponse(
      id: json['id']?.toString() ?? '',
      checkId: json['checkId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      backgroundColor: json['backgroundColor']?.toString() ?? '',
      shareCode: json['shareCode']?.toString() ?? '',
      isOwner: json['isOwner'] as bool? ?? false,
      myVoteOptionId: json['myVoteOptionId']?.toString(),
      myCustomAnswer: json['myCustomAnswer']?.toString(),
      totalVotes: _asInt(json['totalVotes']),
      customAnswerVotes: _asInt(json['customAnswerVotes']),
      minVotes: _asInt(json['minVotes']) ?? AppLimits.minVotesToReveal,
      voteProgress: _asInt(json['voteProgress']) ?? 0,
      resultsUnlocked: json['resultsUnlocked'] as bool? ?? false,
      options: [
        for (final option in rawOptions.whereType<Map>())
          UserCheckOptionResponse.fromJson(Map<String, dynamic>.from(option)),
      ],
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      isClosed: json['isClosed'] as bool? ?? false,
      closedAt: DateTime.tryParse(json['closedAt']?.toString() ?? ''),
      status: json['status']?.toString() ?? '',
      isFunCard: isFunCard,
    );
  }
}
