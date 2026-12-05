import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yakku/core/sync/sync_policy.dart';
import 'package:yakku/data/models/checks/check_response.dart';
import 'package:yakku/data/models/checks/fun_card_type.dart';
import 'package:yakku/data/models/feed/cached_feed_card.dart';
import 'package:yakku/data/repositories/check_api_repository.dart';
import 'package:yakku/data/repositories/feed_store.dart';

/// The Home feed (live checks and fun cards): painted from the device first,
/// refreshed from the API, and usable offline.
///
/// Two things the user does are kept on the device and sent to the server in
/// the background: making a card sets `consumedByUser` (the card leaves the
/// feed at once; making itself still needs the server), and saving or unsaving
/// a fun card is flagged `isSync == false` until the server has it.
class HomeRepository extends ChangeNotifier {
  HomeRepository({required this._checkApi, required this._store});

  final CheckApiRepository _checkApi;
  final FeedStore _store;
  final SingleFlightSync _sync = SingleFlightSync();

  /// What is on the device, or null when there is nothing to show yet (first
  /// launch, or the store could not be opened).
  Future<HomeChecks?> cachedHome() async {
    if (!_store.isReady) return null;
    try {
      final live = await _store.readBucket(CachedFeedCard.liveBucket);
      final types = await _store.readFunTypes();
      if (live.isEmpty && types.isEmpty) return null;
      return HomeChecks(
        checks: live,
        myChecks: const [],
        funTypes: [
          for (final type in types)
            FunCardType(
              typeId: type.typeId.isEmpty ? null : type.typeId,
              name: type.name,
              totalCount: type.totalCount,
              cards: await _store.readBucket(
                CachedFeedCard.funBucket(type.typeId),
              ),
            ),
        ],
      );
    } catch (error) {
      _log('read cache failed: $error');
      return null;
    }
  }

  /// Loads the Home data from the API, stores it, and returns what to show
  /// (with the user's own pending changes applied). Throws when the API call
  /// fails; the cache is left as it was.
  Future<HomeChecks> refreshHome({required bool loggedIn}) async {
    final data = await _checkApi.loadHome(loggedIn: loggedIn);
    if (!_store.isReady) return data;
    try {
      await _store.replaceBucket(CachedFeedCard.liveBucket, data.checks);
      for (final type in data.funTypes) {
        await _store.replaceBucket(
          CachedFeedCard.funBucket(type.typeId ?? ''),
          type.cards,
        );
      }
      await _store.replaceFunTypes([
        for (final type in data.funTypes)
          (
            typeId: type.typeId ?? '',
            name: type.name,
            totalCount: type.totalCount,
          ),
      ]);
      return await cachedHome() ?? data;
    } catch (error) {
      _log('write cache failed: $error');
      return data;
    }
  }

  /// The stored "See all" list of one fun-card type, or empty.
  Future<List<CheckResponse>> cachedFunList(String typeId) async {
    if (!_store.isReady) return const [];
    try {
      return await _store.readBucket(CachedFeedCard.funAllBucket(typeId));
    } catch (error) {
      _log('read fun list failed: $error');
      return const [];
    }
  }

  /// Loads the whole "See all" list of one type, stores it, and returns it.
  Future<List<CheckResponse>> refreshFunList(String typeId) async {
    final cards = await _checkApi.getFunCardsOfType(typeId);
    if (!_store.isReady) return cards;
    try {
      final bucket = CachedFeedCard.funAllBucket(typeId);
      await _store.replaceBucket(bucket, cards);
      return await _store.readBucket(bucket);
    } catch (error) {
      _log('write fun list failed: $error');
      return cards;
    }
  }

  /// The user made a card. [checkId] leaves the Home feed at once. A question
  /// they wrote themselves has no feed card, so the feed is just reloaded.
  Future<void> noteMade(String? checkId) async {
    final id = checkId?.trim() ?? '';
    if (id.isEmpty) {
      notifyListeners();
      return;
    }
    await markConsumed(id);
  }

  /// The user made this card: it leaves the feed now. The server already knows
  /// (the make request just succeeded); the next refresh confirms it.
  Future<void> markConsumed(String checkId) async {
    if (_store.isReady) {
      try {
        await _store.markConsumed(checkId);
      } catch (error) {
        _log('mark consumed failed: $error');
      }
    }
    notifyListeners();
  }

  /// The made card was deleted, so a later refresh may show it again.
  Future<void> releaseConsumed(String checkId) async {
    if (!_store.isReady) return;
    try {
      await _store.clearConsumed(checkId);
    } catch (error) {
      _log('clear consumed failed: $error');
    }
  }

  /// Saves ([saved] true) or unsaves a fun card. With the device store this
  /// never fails offline: the new state shows at once and is sent when the
  /// connection allows. Without it, it is sent directly and throws on failure.
  Future<void> setFunCardSaved(String id, {required bool saved}) async {
    if (!_store.isReady) {
      await _checkApi.setFunCardSaved(id, saved: saved);
      return;
    }
    await _store.setSaved(id, saved: saved);
    _checkApi.recordFunCardSaved(id, saved: saved);
    unawaited(syncPending());
  }

  /// Sends every unsynced save or unsave. Never throws; a call while one run
  /// is going queues another pass, and the future completes when all is done.
  Future<void> syncPending() => _sync.run(_syncOnce);

  Future<void> _syncOnce() async {
    if (!_store.isReady) return;
    for (final pending in await _store.pendingSaves()) {
      try {
        await _checkApi.sendFunCardSaved(pending.checkId, saved: pending.saved);
      } catch (error) {
        switch (classifySyncError(error)) {
          case SyncOutcome.done:
            break; // the card is gone on the server: nothing left to send
          case SyncOutcome.skip:
            _log('save ${pending.checkId} rejected: $error');
            continue;
          case SyncOutcome.retryLater:
            _log('save ${pending.checkId} failed: $error');
            return;
        }
      }
      await _store.markSyncedSave(pending.checkId, sent: pending.saved);
    }
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[Home] $message');
  }
}
