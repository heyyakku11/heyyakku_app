import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yakku/core/sync/sync_policy.dart';
import 'package:yakku/data/datasources/user_remote_data_source.dart';
import 'package:yakku/data/models/Poll.dart';
import 'package:yakku/data/repositories/activity_poll_repository.dart';
import 'package:yakku/data/repositories/check_api_repository.dart';
import 'package:yakku/data/repositories/my_cards_store.dart';

/// The "My cards" list: served from the device first, refreshed from the API,
/// and delete-safe offline.
///
/// A delete is flagged in [MyCardsStore] (hidden at once, `isSync` false). The
/// flagged rows are the queue: [syncPendingDeletes] sends them to the server and
/// the store drops each one once the server confirms. Nothing here is kept in
/// memory, so a delete survives the app being closed.
class MyCardsRepository {
  MyCardsRepository({
    required this._activityPolls,
    required this._checkApi,
    required this._userRemote,
    required this._store,
  });

  final ActivityPollRepository _activityPolls;
  final CheckApiRepository _checkApi;
  final UserRemoteDataSource _userRemote;
  final MyCardsStore _store;

  final SingleFlightSync _sync = SingleFlightSync();

  /// What is on the device right now. Empty when nothing is cached or the
  /// store could not be opened.
  Future<List<PollModel>> cached() async {
    if (!_store.isReady) return const [];
    try {
      return await _store.readVisible();
    } catch (error) {
      _log('read cache failed: $error');
      return const [];
    }
  }

  /// Loads every card from the API, stores them, and returns the list to show.
  /// Throws when the API call fails; the cache is left as it was.
  Future<List<PollModel>> refresh() async {
    final polls = await _activityPolls.getCreatedPolls();
    if (!_store.isReady) return polls;
    try {
      await _store.replaceFromServer(polls);
      return await _store.readVisible();
    } catch (error) {
      _log('write cache failed: $error');
      return polls;
    }
  }

  /// Hides the card now and sends the delete to the server in the background.
  /// Without a usable store it deletes on the server directly and throws if
  /// that fails.
  Future<void> delete({required String id, required bool isCheck}) async {
    if (!_store.isReady) {
      await _deleteRemote(id, isCheck);
      return;
    }
    await _store.markDeleted(cardId: id, isCheck: isCheck);
    unawaited(syncPendingDeletes());
  }

  /// Ids of cards deleted on this device that the server has not confirmed yet.
  Future<Set<String>> pendingDeleteIds() async {
    try {
      return await _store.pendingDeleteIds();
    } catch (_) {
      return const {};
    }
  }

  /// Sends every unsynced delete to the server. Never throws. If a run is
  /// already going, another pass is queued and the returned future completes
  /// when everything has finished.
  Future<void> syncPendingDeletes() => _sync.run(_syncOnce);

  Future<void> _syncOnce() async {
    if (!_store.isReady) return;
    final pending = await _store.pendingDeletes();
    for (final row in pending) {
      try {
        await _deleteRemote(row.cardId, row.isCheck);
      } catch (error) {
        switch (classifySyncError(error)) {
          case SyncOutcome.done:
            break; // already gone on the server: treat as synced
          case SyncOutcome.skip:
            _log('delete ${row.uid} rejected: $error');
            continue;
          case SyncOutcome.retryLater:
            _log('delete ${row.uid} failed: $error');
            return;
        }
      }
      await _store.markSynced(row.uid);
    }
  }

  Future<void> _deleteRemote(String id, bool isCheck) {
    return isCheck ? _checkApi.deleteMyCheck(id) : _userRemote.deletePoll(id);
  }

  /// Wipes the device copy (logout).
  Future<void> clear() async {
    if (!_store.isReady) return;
    await _store.clearAll();
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[MyCards] $message');
  }
}
