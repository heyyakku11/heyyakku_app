import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yakku/data/models/checks/check_response.dart';
import 'package:yakku/data/models/feed/cached_feed_card.dart';
import 'package:yakku/data/models/feed/cached_fun_type.dart';
import 'package:yakku/data/models/feed/cached_notification.dart';
import 'package:yakku/data/models/notification/app_notification.dart';

/// A fun-card save or unsave the server has not seen yet.
typedef PendingSave = ({String checkId, bool saved});

/// On-device copy of the Home feed (live checks, fun cards) and the Activity
/// notifications, in its own Isar instance.
///
/// What the user changes locally is flagged `isSync == false` until the server
/// has it: a fun card's saved state and a notification's read state. Those
/// flagged rows are the queue the sync services send, so they survive the app
/// being closed. `consumedByUser` on a card is the user having made it.
class FeedStore {
  static const _name = 'yakku_feed';

  /// Holds a pending save for a card that is not in any feed list (for example
  /// unsaving from the saved list). Never shown; removed once synced.
  static const _pendingBucket = 'pending';

  Isar? _isar;

  bool get isReady => _isar != null && _isar!.isOpen;

  Future<void> open() async {
    if (isReady) return;
    final existing = Isar.getInstance(_name);
    if (existing != null && existing.isOpen) {
      _isar = existing;
      return;
    }
    final directory = await getApplicationDocumentsDirectory();
    try {
      _isar = await _openAt(directory.path);
    } on IsarError catch (error) {
      if (!error.toString().toLowerCase().contains('schema')) rethrow;
      await _deleteDatabase(directory.path);
      _isar = await _openAt(directory.path);
    }
  }

  Future<Isar> _openAt(String directory) {
    return Isar.open(
      [CachedFeedCardSchema, CachedFunTypeSchema, CachedNotificationSchema],
      directory: directory,
      name: _name,
      inspector: false,
    );
  }

  Future<void> _deleteDatabase(String directory) async {
    for (final name in ['$_name.isar', '$_name.isar.lock']) {
      final file = File('$directory${Platform.pathSeparator}$name');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  // ---- cards -------------------------------------------------------------

  /// The cards of one bucket in server order, with the user's flags applied.
  Future<List<CheckResponse>> readBucket(String bucket) async {
    final isar = _requireOpen();
    final rows = await isar.cachedFeedCards
        .filter()
        .bucketEqualTo(bucket)
        .sortByPosition()
        .findAll();
    return [for (final row in rows) row.toCheck()];
  }

  /// Stores the cards the server returned for [bucket]. Cards the server no
  /// longer lists are removed. The saved state of a card the user changed and
  /// the server has not seen yet is kept. A card the user already made stays
  /// consumed until that made card is deleted.
  Future<void> replaceBucket(String bucket, List<CheckResponse> checks) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final pending = await _pendingSaves(isar);
      final existing = await isar.cachedFeedCards
          .filter()
          .bucketEqualTo(bucket)
          .findAll();
      final byUid = {for (final row in existing) row.uid: row};

      final keep = <String>{};
      final toPut = <CachedFeedCard>[];
      for (var i = 0; i < checks.length; i++) {
        final row = CachedFeedCard.fromCheck(
          checks[i],
          bucket: bucket,
          position: i,
        );
        if (row == null) continue;
        keep.add(row.uid);
        final local = byUid[row.uid];
        if (local != null) row.id = local.id;
        final pendingSaved = pending[row.checkId];
        if (pendingSaved != null) {
          row
            ..isSaved = pendingSaved
            ..isSync = false;
        }
        // A card the user just made stays out of the feed even when this
        // refresh still says it is unused. Deleting the made card clears it.
        if (local != null && local.consumedByUser) {
          row.consumedByUser = true;
        }
        toPut.add(row);
      }

      await isar.cachedFeedCards.deleteAll([
        for (final row in existing)
          if (!keep.contains(row.uid)) row.id,
      ]);
      await isar.cachedFeedCards.putAll(toPut);
    });
  }

  Future<List<CachedFunType>> readFunTypes() async {
    final isar = _requireOpen();
    final rows = await isar.cachedFunTypes.where().findAll();
    rows.sort((a, b) => a.position.compareTo(b.position));
    return rows;
  }

  /// Stores the fun-card types of the Home feed, in server order. [types]
  /// holds `(typeId, name, totalCount)`; the cards go in [replaceBucket].
  Future<void> replaceFunTypes(
    List<({String typeId, String name, int totalCount})> types,
  ) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final existing = await isar.cachedFunTypes.where().findAll();
      final byType = {for (final row in existing) row.typeId: row};
      final keep = <String>{};
      final toPut = <CachedFunType>[];
      for (var i = 0; i < types.length; i++) {
        final type = types[i];
        keep.add(type.typeId);
        toPut.add(
          CachedFunType()
            ..id = byType[type.typeId]?.id ?? Isar.autoIncrement
            ..typeId = type.typeId
            ..name = type.name
            ..totalCount = type.totalCount
            ..position = i,
        );
      }
      await isar.cachedFunTypes.deleteAll([
        for (final row in existing)
          if (!keep.contains(row.typeId)) row.id,
      ]);
      await isar.cachedFunTypes.putAll(toPut);

      // Cards of a type the server no longer lists would be orphans.
      final keepBuckets = {
        for (final type in types) CachedFeedCard.funBucket(type.typeId),
      };
      final orphans = await isar.cachedFeedCards
          .filter()
          .bucketStartsWith('fun:')
          .findAll();
      await isar.cachedFeedCards.deleteAll([
        for (final row in orphans)
          if (!keepBuckets.contains(row.bucket)) row.id,
      ]);
    });
  }

  /// The made card was deleted, so it can show in the feed again.
  Future<void> clearConsumed(String checkId) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final rows = await isar.cachedFeedCards
          .filter()
          .checkIdEqualTo(checkId)
          .findAll();
      for (final row in rows) {
        row.consumedByUser = false;
      }
      await isar.cachedFeedCards.putAll(rows);
    });
  }

  /// The user made this card: every copy of it leaves the feed.
  Future<void> markConsumed(String checkId) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final rows = await isar.cachedFeedCards
          .filter()
          .checkIdEqualTo(checkId)
          .findAll();
      for (final row in rows) {
        row.consumedByUser = true;
      }
      await isar.cachedFeedCards.putAll(rows);
    });
  }

  /// Saves or unsaves a fun card on the device and flags it for the server.
  Future<void> setSaved(String checkId, {required bool saved}) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final rows = await isar.cachedFeedCards
          .filter()
          .checkIdEqualTo(checkId)
          .findAll();
      if (rows.isEmpty) {
        rows.add(
          CachedFeedCard()
            ..uid = CachedFeedCard.uidFor(_pendingBucket, checkId)
            ..bucket = _pendingBucket
            ..checkId = checkId,
        );
      }
      for (final row in rows) {
        row
          ..isSaved = saved
          ..isSync = false
          ..updatedAt = DateTime.now();
      }
      await isar.cachedFeedCards.putAll(rows);
    });
  }

  /// Saves and unsaves the server has not seen yet, one per card.
  Future<List<PendingSave>> pendingSaves() async {
    final isar = _requireOpen();
    final map = await _pendingSaves(isar);
    return [
      for (final entry in map.entries)
        (checkId: entry.key, saved: entry.value),
    ];
  }

  /// Marks the save as sent, unless the user changed it again while the
  /// request was in flight (then it stays pending with the newer value).
  Future<void> markSyncedSave(String checkId, {required bool sent}) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final rows = await isar.cachedFeedCards
          .filter()
          .checkIdEqualTo(checkId)
          .findAll();
      final done = <int>[];
      final updated = <CachedFeedCard>[];
      for (final row in rows) {
        if (row.isSaved != sent) continue;
        if (row.bucket == _pendingBucket) {
          done.add(row.id);
        } else {
          row.isSync = true;
          updated.add(row);
        }
      }
      await isar.cachedFeedCards.deleteAll(done);
      await isar.cachedFeedCards.putAll(updated);
    });
  }

  Future<Map<String, bool>> _pendingSaves(Isar isar) async {
    final rows = await isar.cachedFeedCards
        .filter()
        .isSyncEqualTo(false)
        .findAll();
    return {for (final row in rows) row.checkId: row.isSaved};
  }

  // ---- notifications -----------------------------------------------------

  /// Every stored notification, newest first.
  Future<List<AppNotification>> readNotifications() async {
    final isar = _requireOpen();
    final rows = await isar.cachedNotifications.where().findAll();
    rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return [for (final row in rows) row.toNotification()];
  }

  /// Stores the newest page as the whole list. Older rows go, except the ones
  /// with a read mark the server has not seen yet.
  Future<void> replaceNotifications(List<AppNotification> page) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final existing = await isar.cachedNotifications.where().findAll();
      final byId = {for (final row in existing) row.notifId: row};
      final keep = <String>{};
      final toPut = _merge(page, byId, keep);
      await isar.cachedNotifications.deleteAll([
        for (final row in existing)
          if (!keep.contains(row.notifId) && row.isSync) row.id,
      ]);
      await isar.cachedNotifications.putAll(toPut);
    });
  }

  /// Adds a further page (load more) without dropping what is stored.
  Future<void> appendNotifications(List<AppNotification> items) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final existing = await isar.cachedNotifications.where().findAll();
      final byId = {for (final row in existing) row.notifId: row};
      await isar.cachedNotifications.putAll(_merge(items, byId, <String>{}));
    });
  }

  List<CachedNotification> _merge(
    List<AppNotification> items,
    Map<String, CachedNotification> byId,
    Set<String> keep,
  ) {
    final out = <CachedNotification>[];
    for (final item in items) {
      final row = CachedNotification.fromNotification(item);
      keep.add(row.notifId);
      final local = byId[row.notifId];
      if (local != null) {
        row.id = local.id;
        // A read mark the server has not seen yet wins over its older copy.
        if (!local.isSync) {
          row
            ..isRead = local.isRead
            ..isSync = false;
        }
      }
      out.add(row);
    }
    return out;
  }

  /// Marks one notification read and flags it for the server. False when it
  /// is not stored (the caller then talks to the server directly).
  Future<bool> markRead(String id) async {
    final isar = _requireOpen();
    return isar.writeTxn(() async {
      final row = await isar.cachedNotifications.getByNotifId(id);
      if (row == null) return false;
      if (!row.isRead) {
        row
          ..isRead = true
          ..isSync = false;
        await isar.cachedNotifications.putByNotifId(row);
      }
      return true;
    });
  }

  /// Marks every stored unread notification read and flags them.
  Future<void> markAllRead() async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final rows = await isar.cachedNotifications
          .filter()
          .isReadEqualTo(false)
          .findAll();
      for (final row in rows) {
        row
          ..isRead = true
          ..isSync = false;
      }
      await isar.cachedNotifications.putAll(rows);
    });
  }

  Future<int> unreadCount() async {
    final isar = _requireOpen();
    return isar.cachedNotifications.filter().isReadEqualTo(false).count();
  }

  Future<List<String>> pendingReadIds() async {
    final isar = _requireOpen();
    final rows = await isar.cachedNotifications
        .filter()
        .isSyncEqualTo(false)
        .findAll();
    return [for (final row in rows) row.notifId];
  }

  Future<void> markSyncedRead(String id) async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final row = await isar.cachedNotifications.getByNotifId(id);
      if (row == null || row.isSync) return;
      row.isSync = true;
      await isar.cachedNotifications.putByNotifId(row);
    });
  }

  /// The server accepted "mark all read", so every local read mark is synced.
  Future<void> markAllReadSynced() async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      final rows = await isar.cachedNotifications
          .filter()
          .isSyncEqualTo(false)
          .findAll();
      for (final row in rows) {
        row.isSync = true;
      }
      await isar.cachedNotifications.putAll(rows);
    });
  }

  // ---- lifecycle ---------------------------------------------------------

  Future<void> clearAll() async {
    final isar = _requireOpen();
    await isar.writeTxn(() async {
      await isar.cachedFeedCards.clear();
      await isar.cachedFunTypes.clear();
      await isar.cachedNotifications.clear();
    });
  }

  Future<void> close() async {
    final isar = _isar;
    _isar = null;
    if (isar != null && isar.isOpen) {
      await isar.close();
    }
  }

  Isar _requireOpen() {
    final isar = _isar;
    if (isar == null || !isar.isOpen) {
      throw StateError('FeedStore is not open');
    }
    return isar;
  }
}
