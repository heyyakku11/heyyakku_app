import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/data/models/card_share/card_share_route.dart';
import 'package:yakku/data/repositories/card_share_api_repository.dart';

/// Maps a share adapter id to the API `shareRoute`, or null when the
/// destination is not tracked.
CardShareRoute? cardShareRouteFor(SharePlatformId id) {
  if (id == SharePlatformId.instagramDm ||
      id == SharePlatformId.instagramStory) {
    return CardShareRoute.instagram;
  }
  if (id == SharePlatformId.whatsapp) return CardShareRoute.whatsapp;
  if (id == SharePlatformId.snapchat) return CardShareRoute.snapchat;
  if (id.value == 'facebook') return CardShareRoute.facebook;
  if (id == SharePlatformId.copyLink) return CardShareRoute.copyLink;
  return null;
}

/// Fire-and-forget share tracking for [runShare] / [ShareCoordinator], which
/// have no [BuildContext]. Bound once from `main.dart` with the authenticated
/// API client.
abstract final class CardShareTracking {
  static CardShareApiRepository? _api;

  static void bind(CardShareApiRepository api) => _api = api;

  /// Records one completed share, which makes a new card live. No-ops for
  /// untracked destinations, empty codes, or when unbound. Errors are logged only — never surfaced to the user.
  static void record(SharePlatformId id, String shareCode) {
    final api = _api;
    final route = cardShareRouteFor(id);
    final code = shareCode.trim();
    if (api == null || route == null || code.isEmpty) return;
    unawaited(() async {
      try {
        await api.track(shareCode: code, route: route);
      } catch (e, st) {
        debugPrint('CardShareTracking.record failed: $e\n$st');
      }
    }());
  }
}
