import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yakku/core/sync/sync_policy.dart';
import 'package:yakku/data/datasources/notification_remote_data_source.dart';
import 'package:yakku/data/models/notification/app_notification.dart';
import 'package:yakku/data/repositories/feed_store.dart';

/// The Activity notifications: painted from the device first, refreshed from
/// the API, and readable offline.
///
/// A read mark is applied on the device at once and flagged `isSync == false`
/// until the server has it; [syncPending] sends the flagged ones.
class ActivityRepository {
  ActivityRepository({required this._remote, required this._store});

  final NotificationRemoteDataSource _remote;
  final FeedStore _store;
  final SingleFlightSync _sync = SingleFlightSync();

  /// What is on the device, newest first. Empty when nothing is stored.
  Future<List<AppNotification>> cachedNotifications() async {
    if (!_store.isReady) return const [];
    try {
      return await _store.readNotifications();
    } catch (error) {
      _log('read cache failed: $error');
      return const [];
    }
  }

  /// Loads the newest page, stores it as the list, and returns it with the
  /// cursor for the next page. Throws when the API call fails; the cache is
  /// left as it was.
  Future<NotificationsPage> refreshNotifications() async {
    final page = await _remote.getNotifications();
    if (!_store.isReady) return page;
    try {
      await _store.replaceNotifications(page.items);
      return NotificationsPage(
        items: await _store.readNotifications(),
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
      );
    } catch (error) {
      _log('write cache failed: $error');
      return page;
    }
  }

  /// The next page (needs internet). It is stored too, so the list a user
  /// scrolled through is there offline.
  Future<NotificationsPage> loadMore(String cursor) async {
    final page = await _remote.getNotifications(cursor: cursor);
    if (_store.isReady) {
      try {
        await _store.appendNotifications(page.items);
      } catch (error) {
        _log('append cache failed: $error');
      }
    }
    return page;
  }

  /// Marks one notification read on the device and sends it in the background.
  /// One that is not stored (a push for a notification never loaded) goes to
  /// the server directly and throws if that fails.
  Future<void> markRead(String id) async {
    if (!_store.isReady || !await _store.markRead(id)) {
      await _remote.markRead(id);
      return;
    }
    unawaited(syncPending());
  }

  /// Marks everything read on the device, then asks the server once. If that
  /// fails the marks stay pending and go one by one later. Never throws when
  /// the device store is available.
  Future<void> markAllRead() async {
    if (!_store.isReady) {
      await _remote.markAllRead();
      return;
    }
    await _store.markAllRead();
    try {
      await _remote.markAllRead();
      await _store.markAllReadSynced();
    } catch (error) {
      _log('mark all read deferred: $error');
    }
  }

  /// The number for the Activity badge. The server's count when it answers
  /// (less the read marks it has not seen yet), else what the device knows.
  Future<int> unreadCount() async {
    int? remote;
    Object? failure;
    try {
      remote = await _remote.getUnreadCount();
    } catch (error) {
      failure = error;
    }
    if (!_store.isReady) {
      if (remote != null) return remote;
      throw failure!;
    }
    if (remote == null) return _store.unreadCount();
    final pending = (await _store.pendingReadIds()).length;
    return remote > pending ? remote - pending : 0;
  }

  /// Sends every read mark the server has not seen. Never throws; a call while
  /// one run is going queues another pass, and the future completes when all
  /// is done.
  Future<void> syncPending() => _sync.run(_syncOnce);

  Future<void> _syncOnce() async {
    if (!_store.isReady) return;
    for (final id in await _store.pendingReadIds()) {
      try {
        await _remote.markRead(id);
      } catch (error) {
        switch (classifySyncError(error)) {
          case SyncOutcome.done:
            break; // the notification is gone on the server
          case SyncOutcome.skip:
            _log('read $id rejected: $error');
            continue;
          case SyncOutcome.retryLater:
            _log('read $id failed: $error');
            return;
        }
      }
      await _store.markSyncedRead(id);
    }
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[Activity] $message');
  }
}
