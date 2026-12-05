import 'package:yakku/data/models/auth/api_response.dart';

/// Counters returned after a successful share track.
class CardShareResponse {
  const CardShareResponse({
    required this.shareCode,
    required this.cardType,
    required this.instagram,
    required this.whatsapp,
    required this.snapchat,
    required this.facebook,
    required this.updatedAt,
  });

  final String shareCode;

  /// `poll` | `check` | `personality` (server casing).
  final String cardType;
  final int instagram;
  final int whatsapp;
  final int snapchat;
  final int facebook;
  final DateTime updatedAt;

  factory CardShareResponse.fromJson(Map<String, dynamic> json) {
    return CardShareResponse(
      shareCode: (json['shareCode'] as String? ?? '').trim(),
      cardType: (json['cardType'] as String? ?? '').trim(),
      instagram: _asInt(json['instagram']),
      whatsapp: _asInt(json['whatsapp']),
      snapchat: _asInt(json['snapchat']),
      facebook: _asInt(json['facebook']),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

CardShareResponse parseCardShareResponse(Map<String, dynamic>? body) {
  if (body == null) throw StateError('Empty card-share response');
  final apiResponse = ApiResponse<CardShareResponse>.fromJson(
    body,
    (json) => CardShareResponse.fromJson(
      json is Map ? Map<String, dynamic>.from(json) : const {},
    ),
  );
  final data = apiResponse.data;
  if (!apiResponse.success || data == null) {
    throw StateError(apiResponse.message ?? 'Could not record this share');
  }
  return data;
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}
